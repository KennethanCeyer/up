# Install a prebuilt up compiler release into a versioned store and onto PATH on Windows.
$ErrorActionPreference = "Stop"

$Repo = if ($env:UP_REPO) { $env:UP_REPO } else { "KennethanCeyer/up" }
$InstallRoot = if ($env:UP_HOME) { $env:UP_HOME } elseif ($env:UP_INSTALL_DIR) { $env:UP_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "up" }
$BinDir = Join-Path $InstallRoot "bin"
$RuntimeDir = Join-Path $InstallRoot "runtime"
$Version = if ($env:UP_VERSION) { $env:UP_VERSION } else { "latest" }
$DoPin = if ($env:UP_PIN -eq "1") { $true } else { $false }

function Resolve-LatestTag {
    param([string]$RepoName)
    try {
        $resp = Invoke-WebRequest -Uri "https://github.com/$RepoName/releases/latest" -MaximumRedirection 0 -ErrorAction SilentlyContinue
        $loc = $resp.Headers["Location"]
        if ($loc -and $loc -match "/releases/tag/([^/?#]+)") {
            return $Matches[1]
        }
    } catch {
        $loc = $null
        if ($_.Exception.Response -and $_.Exception.Response.Headers) {
            $loc = $_.Exception.Response.Headers.Location
            if ($loc) { $loc = $loc.ToString() }
        }
        if ($loc -and $loc -match "/releases/tag/([^/?#]+)") {
            return $Matches[1]
        }
    }
    $headers = @{ "User-Agent" = "up-installer" }
    if ($env:GITHUB_TOKEN) { $headers["Authorization"] = "Bearer $($env:GITHUB_TOKEN)" }
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$RepoName/releases/latest" -Headers $headers
    return $release.tag_name
}

if ($Version -eq "latest") {
    $Tag = Resolve-LatestTag -RepoName $Repo
    if (-not $Tag) {
        throw "Could not resolve latest release tag for $Repo"
    }
} else {
    $Tag = if ($Version.StartsWith("v")) { $Version } else { "v$Version" }
}
$Ver = $Tag.TrimStart("v", "V")

$Archive = "up-$Tag-windows-x86_64.zip"
$BaseUrl = "https://github.com/$Repo/releases/download/$Tag"
$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("up-install-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $TmpDir -Force | Out-Null

try {
    $ZipPath = Join-Path $TmpDir $Archive
    $SumsPath = Join-Path $TmpDir "SHA256SUMS.txt"

    Write-Host "Downloading $Archive..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri "$BaseUrl/$Archive" -OutFile $ZipPath -UseBasicParsing

    try {
        Invoke-WebRequest -Uri "$BaseUrl/SHA256SUMS.txt" -OutFile $SumsPath -UseBasicParsing
        $ExpectedLine = Get-Content $SumsPath | Where-Object { $_ -match ("\s+\*?" + [regex]::Escape($Archive) + "$") } | Select-Object -First 1
        if ($ExpectedLine) {
            $Expected = ($ExpectedLine -split "\s+")[0].ToLowerInvariant()
            $Actual = (Get-FileHash -Path $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($Actual -ne $Expected) {
                throw "SHA-256 mismatch for $Archive (expected $Expected, got $Actual)"
            }
        }
    } catch {
        if ($_.Exception.Message -like "SHA-256 mismatch*") { throw }
    }

    $ExtractDir = Join-Path $TmpDir "extract"
    Expand-Archive -Path $ZipPath -DestinationPath $ExtractDir -Force

    $SrcBin = Join-Path $ExtractDir "bin\up.exe"
    $SrcRuntime = Join-Path $ExtractDir "runtime"
    if (-not (Test-Path $SrcBin) -or -not (Test-Path $SrcRuntime)) {
        throw "Unexpected archive layout in $Archive"
    }

    # Populate versioned toolchain store
    $VerDir = Join-Path (Join-Path $InstallRoot "versions") $Ver
    $VerBinDir = Join-Path $VerDir "bin"
    $VerRuntimeDir = Join-Path $VerDir "runtime"
    New-Item -ItemType Directory -Path $VerBinDir -Force | Out-Null
    Copy-Item -Path $SrcBin -Destination (Join-Path $VerBinDir "up.exe") -Force
    if (Test-Path $VerRuntimeDir) { Remove-Item -Path $VerRuntimeDir -Recurse -Force }
    Copy-Item -Path $SrcRuntime -Destination $VerRuntimeDir -Recurse -Force

    $SrcLib = Join-Path $ExtractDir "lib"
    if (Test-Path $SrcLib) {
        $VerLibDir = Join-Path $VerDir "lib"
        if (Test-Path $VerLibDir) { Remove-Item -Path $VerLibDir -Recurse -Force }
        Copy-Item -Path $SrcLib -Destination $VerLibDir -Recurse -Force
    }
    Set-Content -Path (Join-Path $InstallRoot "default") -Value $Ver -NoNewline

    # Sync active bin, runtime, and lib
    New-Item -ItemType Directory -Path $BinDir -Force | Out-Null
    Copy-Item -Path $SrcBin -Destination (Join-Path $BinDir "up.exe") -Force
    if (Test-Path $RuntimeDir) { Remove-Item -Path $RuntimeDir -Recurse -Force }
    Copy-Item -Path $SrcRuntime -Destination $RuntimeDir -Recurse -Force

    $LibDir = Join-Path $InstallRoot "lib"
    if (Test-Path $SrcLib) {
        if (Test-Path $LibDir) { Remove-Item -Path $LibDir -Recurse -Force }
        Copy-Item -Path $SrcLib -Destination $LibDir -Recurse -Force
    }

    if ($DoPin) {
        Set-Content -Path ".up-version" -Value $Ver -NoNewline
    }

    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if (-not $UserPath) { $UserPath = "" }
    $PathParts = $UserPath -split ";" | Where-Object { $_ -ne "" }
    if ($PathParts -notcontains $BinDir) {
        $NewPath = if ($UserPath) { "$UserPath;$BinDir" } else { $BinDir }
        [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
        $env:Path = "$env:Path;$BinDir"
        Write-Host "info added $BinDir to User PATH" -ForegroundColor Yellow
    }

    Write-Host "ok   installed up $Tag -> $BinDir\up.exe (store: $VerDir)" -ForegroundColor Green
    Write-Host "info run 'up env' to inspect or export environment configuration"
} finally {
    if (Test-Path $TmpDir) {
        Remove-Item -Path $TmpDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
