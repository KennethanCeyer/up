package repl

import (
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
	"syscall"
	"unsafe"
)

const (
	ioctlTCGETS = 0x5401
	ioctlTCSETS = 0x5402
)

type linuxTermios struct {
	Iflag  uint32
	Oflag  uint32
	Cflag  uint32
	Lflag  uint32
	Line   uint8
	Cc     [32]uint8
	Ispeed uint32
	Ospeed uint32
}

func isTerminal(fd uintptr) bool {
	var t linuxTermios
	_, _, errno := syscall.Syscall(syscall.SYS_IOCTL, fd, ioctlTCGETS, uintptr(unsafe.Pointer(&t)))
	return errno == 0
}

func enableRawMode(fd uintptr) (*linuxTermios, error) {
	var orig linuxTermios
	_, _, errno := syscall.Syscall(syscall.SYS_IOCTL, fd, ioctlTCGETS, uintptr(unsafe.Pointer(&orig)))
	if errno != 0 {
		return nil, errno
	}
	raw := orig
	// Disable ICANON (0x2), ECHO (0x8), ISIG (0x1) so we handle Ctrl-C/D and arrows cleanly
	raw.Lflag &^= 0x0001 | 0x0002 | 0x0008
	raw.Iflag &^= 0x0100 | 0x0400 // ICRNL, IXON
	raw.Cc[6] = 1                 // VMIN = 1
	raw.Cc[5] = 0                 // VTIME = 0
	_, _, errno = syscall.Syscall(syscall.SYS_IOCTL, fd, ioctlTCSETS, uintptr(unsafe.Pointer(&raw)))
	if errno != 0 {
		return nil, errno
	}
	return &orig, nil
}

func restoreTermMode(fd uintptr, orig *linuxTermios) {
	if orig != nil {
		syscall.Syscall(syscall.SYS_IOCTL, fd, ioctlTCSETS, uintptr(unsafe.Pointer(orig)))
	}
}

func loadHistory(path string) []string {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil
	}
	var out []string
	for _, ln := range strings.Split(string(data), "\n") {
		if strings.TrimSpace(ln) != "" {
			out = append(out, ln)
		}
	}
	return out
}

func appendHistory(path, line string) {
	if strings.TrimSpace(line) == "" {
		return
	}
	f, err := os.OpenFile(path, os.O_CREATE|os.O_WRONLY|os.O_APPEND, 0600)
	if err != nil {
		return
	}
	defer f.Close()
	_, _ = fmt.Fprintln(f, line)
}

func runTTYLoop(sess *Session) error {
	home, _ := os.UserHomeDir()
	histPath := filepath.Join(home, ".up_history")
	history := loadHistory(histPath)

	var multi strings.Builder
	for {
		prompt := "up> "
		if multi.Len() > 0 {
			prompt = "... "
		}
		line, eof, interrupted, err := readInteractiveLine(prompt, history, sess)
		if err != nil {
			return err
		}
		if interrupted {
			multi.Reset()
			fmt.Println("^C")
			continue
		}
		if eof {
			if multi.Len() == 0 {
				fmt.Println()
				return nil
			}
			multi.Reset()
			fmt.Println()
			continue
		}
		if strings.TrimSpace(line) != "" {
			if len(history) == 0 || history[len(history)-1] != line {
				history = append(history, line)
				appendHistory(histPath, line)
			}
		}
		if multi.Len() > 0 {
			multi.WriteByte('\n')
		}
		multi.WriteString(line)
		if NeedsMoreInput(multi.String()) {
			continue
		}
		src := multi.String()
		multi.Reset()

		res, err := sess.Eval(src)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			continue
		}
		if res.Stdout != "" {
			fmt.Print(res.Stdout)
		}
		if res.Stderr != "" {
			fmt.Fprint(os.Stderr, res.Stderr)
		}
		if res.Quit {
			return nil
		}
	}
}

func readInteractiveLine(prompt string, history []string, sess *Session) (string, bool, bool, error) {
	fd := os.Stdin.Fd()
	orig, err := enableRawMode(fd)
	if err != nil {
		return "", false, false, err
	}
	defer restoreTermMode(fd, orig)

	var buf []rune
	cursor := 0
	histIdx := len(history)
	savedDraft := ""

	redraw := func() {
		fmt.Printf("\r\033[K%s%s", prompt, string(buf))
		if back := len(buf) - cursor; back > 0 {
			fmt.Printf("\033[%dD", back)
		}
	}
	redraw()

	var b [1]byte
	for {
		n, err := os.Stdin.Read(b[:])
		if err != nil || n == 0 {
			if err == io.EOF {
				return "", true, false, nil
			}
			return "", false, false, err
		}
		ch := b[0]
		switch ch {
		case 13, 10: // Enter
			fmt.Print("\r\n")
			return string(buf), false, false, nil
		case 3: // Ctrl-C
			return "", false, true, nil
		case 4: // Ctrl-D
			if len(buf) == 0 {
				return "", true, false, nil
			}
			if cursor < len(buf) {
				buf = append(buf[:cursor], buf[cursor+1:]...)
				redraw()
			}
		case 127, 8: // Backspace
			if cursor > 0 {
				buf = append(buf[:cursor-1], buf[cursor:]...)
				cursor--
				redraw()
			}
		case 1: // Ctrl-A (Home)
			cursor = 0
			redraw()
		case 5: // Ctrl-E (End)
			cursor = len(buf)
			redraw()
		case 11: // Ctrl-K (kill to end)
			buf = buf[:cursor]
			redraw()
		case 21: // Ctrl-U (clear line)
			buf = nil
			cursor = 0
			redraw()
		case 12: // Ctrl-L (clear screen)
			fmt.Print("\033[2J\033[H")
			redraw()
		case 9: // Tab completion
			start := cursor
			for start > 0 {
				r := buf[start-1]
				if (r >= 'a' && r <= 'z') || (r >= 'A' && r <= 'Z') || (r >= '0' && r <= '9') || r == '_' || r == '.' || r == ':' {
					start--
				} else {
					break
				}
			}
			word := string(buf[start:cursor])
			cands := sess.Complete(word)
			if len(cands) == 1 {
				ins := []rune(cands[0])
				tail := append([]rune(nil), buf[cursor:]...)
				buf = append(buf[:start], ins...)
				cursor = len(buf)
				buf = append(buf, tail...)
				redraw()
			} else if len(cands) > 1 {
				fmt.Printf("\r\n%s\r\n", strings.Join(cands, "  "))
				redraw()
			}
		case 27: // Escape sequence (arrows / Home / End / Delete)
			var seq [2]byte
			if n2, _ := os.Stdin.Read(seq[:1]); n2 == 1 && seq[0] == '[' {
				if n3, _ := os.Stdin.Read(seq[1:2]); n3 == 1 {
					switch seq[1] {
					case 'A': // Up arrow
						if histIdx > 0 {
							if histIdx == len(history) {
								savedDraft = string(buf)
							}
							histIdx--
							buf = []rune(history[histIdx])
							cursor = len(buf)
							redraw()
						}
					case 'B': // Down arrow
						if histIdx < len(history) {
							histIdx++
							if histIdx == len(history) {
								buf = []rune(savedDraft)
							} else {
								buf = []rune(history[histIdx])
							}
							cursor = len(buf)
							redraw()
						}
					case 'C': // Right arrow
						if cursor < len(buf) {
							cursor++
							redraw()
						}
					case 'D': // Left arrow
						if cursor > 0 {
							cursor--
							redraw()
						}
					case 'H': // Home
						cursor = 0
						redraw()
					case 'F': // End
						cursor = len(buf)
						redraw()
					case '3': // Delete (`ESC [ 3 ~`)
						var tilde [1]byte
						_, _ = os.Stdin.Read(tilde[:])
						if cursor < len(buf) {
							buf = append(buf[:cursor], buf[cursor+1:]...)
							redraw()
						}
					}
				}
			}
		default:
			if ch >= 32 {
				r := rune(ch)
				buf = append(buf, 0)
				copy(buf[cursor+1:], buf[cursor:])
				buf[cursor] = r
				cursor++
				redraw()
			}
		}
	}
}
