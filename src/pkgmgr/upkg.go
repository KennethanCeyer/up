package pkgmgr

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"
)

const ManifestFile = "upkg.toml"

// Manifest represents upkg.toml with [package], [dependencies], and [dev] sections.
type Manifest struct {
	Name         string
	Version      string
	Dependencies map[string]string // package name -> remote url (e.g. "github.com/owner/repo[@ref]")
	Dev          map[string]string // dev package name -> remote url
	Dir          string
}

func NewManifest(name, dir string) *Manifest {
	if name == "" {
		name = filepath.Base(dir)
	}
	return &Manifest{
		Name:         name,
		Version:      "0.1.0",
		Dependencies: make(map[string]string),
		Dev:          make(map[string]string),
		Dir:          dir,
	}
}

// FindManifest walks up from startDir looking for upkg.toml. Returns nil if not found.
func FindManifest(startDir string) (*Manifest, error) {
	if startDir == "" {
		var err error
		startDir, err = os.Getwd()
		if err != nil {
			return nil, err
		}
	}
	cur, err := filepath.Abs(startDir)
	if err != nil {
		return nil, err
	}
	for {
		cand := filepath.Join(cur, ManifestFile)
		if st, err := os.Stat(cand); err == nil && !st.IsDir() {
			return LoadManifest(cand)
		}
		parent := filepath.Dir(cur)
		if parent == cur {
			return nil, nil
		}
		cur = parent
	}
}

// LoadManifest parses a upkg.toml file cleanly with zero external dependencies.
func LoadManifest(path string) (*Manifest, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	m := NewManifest("", filepath.Dir(path))
	section := ""
	for lineNo, raw := range strings.Split(string(data), "\n") {
		line := strings.TrimSpace(raw)
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}
		if idx := strings.IndexByte(line, '#'); idx >= 0 {
			// Strip inline comment outside quotes
			inQ := false
			for i := 0; i < len(line); i++ {
				if line[i] == '"' {
					inQ = !inQ
				} else if line[i] == '#' && !inQ {
					line = strings.TrimSpace(line[:i])
					break
				}
			}
		}
		if strings.HasPrefix(line, "[") && strings.HasSuffix(line, "]") {
			section = strings.TrimSpace(line[1 : len(line)-1])
			continue
		}
		eq := strings.IndexByte(line, '=')
		if eq < 0 {
			return nil, fmt.Errorf("%s:%d: invalid entry %q", path, lineNo+1, line)
		}
		k := strings.TrimSpace(line[:eq])
		v := strings.TrimSpace(line[eq+1:])
		v = strings.Trim(v, "\"'")
		switch section {
		case "package":
			if k == "name" {
				m.Name = v
			} else if k == "version" {
				m.Version = v
			}
		case "dependencies", "deps":
			m.Dependencies[k] = v
		case "dev", "dev-dependencies":
			m.Dev[k] = v
		}
	}
	return m, nil
}

// Save writes upkg.toml in deterministic sorted order.
func (m *Manifest) Save() error {
	var sb strings.Builder
	sb.WriteString("[package]\n")
	fmt.Fprintf(&sb, "name = %q\n", m.Name)
	fmt.Fprintf(&sb, "version = %q\n", m.Version)

	sb.WriteString("\n[dependencies]\n")
	depKeys := make([]string, 0, len(m.Dependencies))
	for k := range m.Dependencies {
		depKeys = append(depKeys, k)
	}
	sort.Strings(depKeys)
	for _, k := range depKeys {
		fmt.Fprintf(&sb, "%s = %q\n", k, m.Dependencies[k])
	}

	sb.WriteString("\n[dev]\n")
	devKeys := make([]string, 0, len(m.Dev))
	for k := range m.Dev {
		devKeys = append(devKeys, k)
	}
	sort.Strings(devKeys)
	for _, k := range devKeys {
		fmt.Fprintf(&sb, "%s = %q\n", k, m.Dev[k])
	}

	return os.WriteFile(filepath.Join(m.Dir, ManifestFile), []byte(sb.String()), 0644)
}

// LookupPackage maps a top-level package name from upkg.toml ([dependencies] or [dev]) to its remote URL.
func (m *Manifest) LookupPackage(pkgName string) (string, bool) {
	if m == nil {
		return "", false
	}
	if u, ok := m.Dependencies[pkgName]; ok {
		return u, true
	}
	if u, ok := m.Dev[pkgName]; ok {
		return u, true
	}
	return "", false
}

// PackageCacheDir returns $UP_PKG_DIR or ~/.up/pkg.
func PackageCacheDir() (string, error) {
	if d := os.Getenv("UP_PKG_DIR"); d != "" {
		return d, nil
	}
	home, err := os.UserHomeDir()
	if err != nil {
		return "", err
	}
	return filepath.Join(home, ".up", "pkg"), nil
}

// EnsureGitHubPackage ensures a github.com/<owner>/<repo>[@ref] package is present in the cache and returns its repo dir.
func EnsureGitHubPackage(spec, lockBaseDir string) (string, string, error) {
	norm := strings.TrimPrefix(spec, "https://")
	norm = strings.TrimPrefix(norm, "http://")
	norm = strings.TrimSuffix(norm, ".git")

	rawPath := norm
	ref := ""
	if at := strings.IndexByte(norm, '@'); at >= 0 {
		rawPath = norm[:at]
		ref = norm[at+1:]
	}
	parts := strings.Split(strings.TrimPrefix(rawPath, "github.com/"), "/")
	if len(parts) < 2 || parts[0] == "" || parts[1] == "" {
		return "", "", fmt.Errorf("invalid github.com package spec %q", spec)
	}
	owner, repo := parts[0], parts[1]
	sub := strings.Join(parts[2:], "/")

	pkgRoot, err := PackageCacheDir()
	if err != nil {
		return "", "", err
	}
	repoDir := filepath.Join(pkgRoot, "github.com", owner, repo)
	if _, err := os.Stat(repoDir); os.IsNotExist(err) {
		if err := os.MkdirAll(filepath.Dir(repoDir), 0755); err != nil {
			return "", "", err
		}
		cloneURL := fmt.Sprintf("https://github.com/%s/%s.git", owner, repo)
		cmd := exec.Command("git", "clone", "--depth", "1", cloneURL, repoDir)
		if out, err := cmd.CombinedOutput(); err != nil {
			return "", "", fmt.Errorf("failed to fetch %s: %v (%s)", spec, err, strings.TrimSpace(string(out)))
		}
		if ref != "" {
			if out, err := exec.Command("git", "-C", repoDir, "fetch", "--depth", "1", "origin", ref).CombinedOutput(); err != nil {
				return "", "", fmt.Errorf("failed to fetch ref %q: %v (%s)", ref, err, strings.TrimSpace(string(out)))
			}
			if out, err := exec.Command("git", "-C", repoDir, "checkout", "FETCH_HEAD").CombinedOutput(); err != nil {
				return "", "", fmt.Errorf("failed to checkout ref %q: %v (%s)", ref, err, strings.TrimSpace(string(out)))
			}
		}
		if lockBaseDir != "" {
			recordLock(lockBaseDir, fmt.Sprintf("github.com/%s/%s", owner, repo), repoDir)
		}
	}
	return repoDir, sub, nil
}

func recordLock(baseDir, repoKey, repoDir string) {
	out, err := exec.Command("git", "-C", repoDir, "rev-parse", "HEAD").Output()
	if err != nil {
		return
	}
	sha := strings.TrimSpace(string(out))
	if sha == "" {
		return
	}
	lockPath := filepath.Join(baseDir, "up.lock")
	existing, _ := os.ReadFile(lockPath)
	if strings.Contains(string(existing), repoKey+" ") {
		return
	}
	_ = os.WriteFile(lockPath, append(existing, []byte(repoKey+" "+sha+"\n")...), 0644)
}

// RunCLI executes `up pkg <args...>` or `upkg <args...>`.
func RunCLI(args []string) error {
	if len(args) == 0 {
		printPkgUsage()
		return nil
	}
	cwd, err := os.Getwd()
	if err != nil {
		return err
	}
	sub := args[0]
	rest := args[1:]
	switch sub {
	case "init":
		name := ""
		if len(rest) > 0 {
			name = rest[0]
		}
		m := NewManifest(name, cwd)
		if err := m.Save(); err != nil {
			return err
		}
		fmt.Printf("initialized %s (%s)\n", ManifestFile, m.Name)
		return nil

	case "add":
		isDev := false
		var pos []string
		for _, a := range rest {
			if a == "--dev" || a == "-D" {
				isDev = true
			} else {
				pos = append(pos, a)
			}
		}
		if len(pos) < 2 {
			return fmt.Errorf("usage: upkg add [--dev] <name> <github.com/owner/repo[@ref]>")
		}
		name, url := pos[0], pos[1]
		m, err := FindManifest(cwd)
		if err != nil {
			return err
		}
		if m == nil {
			m = NewManifest("", cwd)
		}
		if isDev {
			m.Dev[name] = url
		} else {
			m.Dependencies[name] = url
		}
		if err := m.Save(); err != nil {
			return err
		}
		scope := "dependencies"
		if isDev {
			scope = "dev"
		}
		fmt.Printf("added [%s] %s = %q to %s\n", scope, name, url, ManifestFile)
		return nil

	case "remove", "rm":
		if len(rest) < 1 {
			return fmt.Errorf("usage: upkg remove <name>")
		}
		m, err := FindManifest(cwd)
		if err != nil || m == nil {
			return fmt.Errorf("no %s found", ManifestFile)
		}
		delete(m.Dependencies, rest[0])
		delete(m.Dev, rest[0])
		if err := m.Save(); err != nil {
			return err
		}
		fmt.Printf("removed %s from %s\n", rest[0], ManifestFile)
		return nil

	case "list":
		m, err := FindManifest(cwd)
		if err != nil || m == nil {
			return fmt.Errorf("no %s found", ManifestFile)
		}
		fmt.Printf("package: %s %s\n", m.Name, m.Version)
		fmt.Println("[dependencies]")
		for k, v := range m.Dependencies {
			fmt.Printf("  %s = %q\n", k, v)
		}
		fmt.Println("[dev]")
		for k, v := range m.Dev {
			fmt.Printf("  %s = %q\n", k, v)
		}
		return nil

	case "install":
		m, err := FindManifest(cwd)
		if err != nil || m == nil {
			return fmt.Errorf("no %s found", ManifestFile)
		}
		all := make(map[string]string)
		for k, v := range m.Dependencies {
			all[k] = v
		}
		for k, v := range m.Dev {
			all[k] = v
		}
		for name, url := range all {
			dir, _, err := EnsureGitHubPackage(url, m.Dir)
			if err != nil {
				return fmt.Errorf("install %s: %w", name, err)
			}
			fmt.Printf("installed %s -> %s\n", name, dir)
		}
		return nil

	default:
		printPkgUsage()
		return fmt.Errorf("unknown upkg subcommand %q", sub)
	}
}

func printPkgUsage() {
	fmt.Println("Usage (upkg == up pkg):")
	fmt.Println("  upkg init [name]                          Create upkg.toml manifest")
	fmt.Println("  upkg add [--dev] <name> <github-url>      Add dependency to [dependencies] or [dev]")
	fmt.Println("  upkg remove <name>                        Remove dependency")
	fmt.Println("  upkg list                                 List configured packages")
	fmt.Println("  upkg install                              Fetch all packages from upkg.toml")
}
