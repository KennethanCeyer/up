package pkgmgr

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

func TestManifestLoadSaveFindAndLookup(t *testing.T) {
	dir := t.TempDir()
	sub := filepath.Join(dir, "a", "b")
	if err := os.MkdirAll(sub, 0755); err != nil {
		t.Fatal(err)
	}

	m := NewManifest("", dir)
	m.Dependencies["httpkit"] = "github.com/acme/httpkit@v1.0.0"
	m.Dev["testkit"] = "github.com/acme/testkit"
	if err := m.Save(); err != nil {
		t.Fatalf("Save failed: %v", err)
	}

	found, err := FindManifest(sub)
	if err != nil || found == nil {
		t.Fatalf("FindManifest failed: m=%v err=%v", found, err)
	}
	if found.Name != filepath.Base(dir) || found.Version != "0.1.0" {
		t.Fatalf("unexpected manifest metadata: %+v", found)
	}
	if u, ok := found.LookupPackage("httpkit"); !ok || u != "github.com/acme/httpkit@v1.0.0" {
		t.Fatalf("LookupPackage(httpkit) = (%q, %v)", u, ok)
	}
	if u, ok := found.LookupPackage("testkit"); !ok || u != "github.com/acme/testkit" {
		t.Fatalf("LookupPackage(testkit) = (%q, %v)", u, ok)
	}
	if _, ok := found.LookupPackage("missing"); ok {
		t.Fatalf("expected missing lookup to return false")
	}
	var nilM *Manifest
	if _, ok := nilM.LookupPackage("x"); ok {
		t.Fatalf("nil manifest lookup must return false")
	}

	// Inline comments and malformed line error
	rawPath := filepath.Join(dir, "custom.toml")
	raw := `# header comment
[package]
name = "demo" # inline comment
version = "1.2.3"

[deps]
a = "github.com/x/y#frag" # trailing

[dev-dependencies]
b = "github.com/x/z"
`
	if err := os.WriteFile(rawPath, []byte(raw), 0644); err != nil {
		t.Fatal(err)
	}
	lm, err := LoadManifest(rawPath)
	if err != nil {
		t.Fatalf("LoadManifest failed: %v", err)
	}
	if lm.Name != "demo" || lm.Version != "1.2.3" || lm.Dependencies["a"] != "github.com/x/y#frag" || lm.Dev["b"] != "github.com/x/z" {
		t.Fatalf("unexpected parsed manifest: %+v", lm)
	}

	badPath := filepath.Join(dir, "bad.toml")
	_ = os.WriteFile(badPath, []byte("[package]\nno_equals_here\n"), 0644)
	if _, err := LoadManifest(badPath); err == nil {
		t.Fatalf("expected error on invalid manifest line")
	}
	if _, err := LoadManifest(filepath.Join(dir, "nonexistent.toml")); err == nil {
		t.Fatalf("expected error on missing manifest file")
	}
	if mNone, err := FindManifest("/tmp"); err != nil {
		t.Fatalf("FindManifest(/tmp) err: %v", err)
	} else if mNone != nil {
		t.Logf("found manifest in ancestor: %+v", mNone)
	}
}

func TestRunCLISubcommandsAndCacheAndLock(t *testing.T) {
	origWD, _ := os.Getwd()
	defer os.Chdir(origWD)

	work := t.TempDir()
	cacheDir := filepath.Join(t.TempDir(), "pkgcache")
	t.Setenv("UP_PKG_DIR", cacheDir)

	if err := os.Chdir(work); err != nil {
		t.Fatal(err)
	}

	if d, err := PackageCacheDir(); err != nil || d != cacheDir {
		t.Fatalf("PackageCacheDir = (%q, %v), want %q", d, err, cacheDir)
	}

	// Help / empty args
	if err := RunCLI(nil); err != nil {
		t.Fatalf("RunCLI(nil) failed: %v", err)
	}
	// Errors when no manifest exists
	if err := RunCLI([]string{"list"}); err == nil {
		t.Fatalf("expected error on list without manifest")
	}
	if err := RunCLI([]string{"remove", "foo"}); err == nil {
		t.Fatalf("expected error on remove without manifest")
	}
	if err := RunCLI([]string{"remove"}); err == nil {
		t.Fatalf("expected usage error on remove without name")
	}
	if err := RunCLI([]string{"install"}); err == nil {
		t.Fatalf("expected error on install without manifest")
	}
	if err := RunCLI([]string{"add", "onlyname"}); err == nil {
		t.Fatalf("expected usage error on add with 1 arg")
	}
	if err := RunCLI([]string{"unknown"}); err == nil {
		t.Fatalf("expected error on unknown subcommand")
	}

	// Init, add normal & --dev, list, remove
	if err := RunCLI([]string{"init", "myproj"}); err != nil {
		t.Fatalf("init failed: %v", err)
	}
	if err := RunCLI([]string{"add", "mylib", "github.com/example/mylib"}); err != nil {
		t.Fatalf("add failed: %v", err)
	}
	if err := RunCLI([]string{"add", "--dev", "mydev", "github.com/example/mydev"}); err != nil {
		t.Fatalf("add --dev failed: %v", err)
	}
	if err := RunCLI([]string{"list"}); err != nil {
		t.Fatalf("list failed: %v", err)
	}

	// Pre-populate cached repos so install & EnsureGitHubPackage succeed offline
	for _, repo := range []string{"mylib", "mydev"} {
		repoDir := filepath.Join(cacheDir, "github.com", "example", repo)
		if err := os.MkdirAll(repoDir, 0755); err != nil {
			t.Fatal(err)
		}
		_ = exec.Command("git", "init", repoDir).Run()
		_ = os.WriteFile(filepath.Join(repoDir, "mod.up"), []byte("pub func hi() -> int { return 1 }\n"), 0644)
		_ = exec.Command("git", "-C", repoDir, "add", ".").Run()
		_ = exec.Command("git", "-C", repoDir, "-c", "user.name=t", "-c", "user.email=t@t", "commit", "-m", "init").Run()
		recordLock(work, "github.com/example/"+repo, repoDir)
		// Calling recordLock twice is idempotent
		recordLock(work, "github.com/example/"+repo, repoDir)
	}
	lockData, err := os.ReadFile(filepath.Join(work, "up.lock"))
	if err != nil || !strings.Contains(string(lockData), "github.com/example/mylib ") {
		t.Fatalf("expected up.lock entry, got %q err=%v", string(lockData), err)
	}

	if err := RunCLI([]string{"install"}); err != nil {
		t.Fatalf("install failed: %v", err)
	}
	if repoDir, sub, err := EnsureGitHubPackage("https://github.com/example/mylib.git", work); err != nil || sub != "" || !strings.HasSuffix(repoDir, "mylib") {
		t.Fatalf("EnsureGitHubPackage cached failed: dir=%q sub=%q err=%v", repoDir, sub, err)
	}
	if _, _, err := EnsureGitHubPackage("github.com/onlyowner", work); err == nil {
		t.Fatalf("expected invalid spec error")
	}
	// Trigger failed clone path on nonexistent local/remote ref via git config override or bad repo
	if _, _, err := EnsureGitHubPackage("github.com/nonexistent-owner-up-test-0000/nonexistent-repo-0000@v0", work); err == nil {
		t.Fatalf("expected clone failure on nonexistent repo")
	}
	// recordLock on non-git dir is a no-op
	recordLock(work, "github.com/example/notgit", t.TempDir())

	if err := RunCLI([]string{"remove", "mydev"}); err != nil {
		t.Fatalf("remove failed: %v", err)
	}
	if err := RunCLI([]string{"rm", "mylib"}); err != nil {
		t.Fatalf("rm failed: %v", err)
	}

	// Default PackageCacheDir when UP_PKG_DIR is empty
	t.Setenv("UP_PKG_DIR", "")
	if d, err := PackageCacheDir(); err != nil || !strings.HasSuffix(d, filepath.Join(".up", "pkg")) {
		t.Fatalf("default PackageCacheDir = (%q, %v)", d, err)
	}
	// FindManifest("") uses cwd
	if m, err := FindManifest(""); err != nil || m == nil {
		t.Fatalf("FindManifest(\"\") = (%v, %v)", m, err)
	}
}
