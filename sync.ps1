param(
    [switch]$Portable
)

$ErrorActionPreference = 'Stop'

$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TargetDir = Join-Path $HOME '.gemini\config'
$TargetFile = Join-Path $TargetDir 'mcp_config.json'
$EdgePath = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'

# Pull latest changes if this folder is a git repo
if (Test-Path (Join-Path $RepoDir '.git')) {
    git -C $RepoDir pull --ff-only
}

# Pick Windows+Edge config by default when Edge is installed, unless -Portable is passed
if (-not $Portable -and (Test-Path $EdgePath)) {
    $SourceFile = Join-Path $RepoDir 'mcp_config.windows-edge.json'
    Write-Host "Using Windows + Microsoft Edge config: $SourceFile"
} else {
    $SourceFile = Join-Path $RepoDir 'mcp_config.json'
    Write-Host "Using portable cross-platform config: $SourceFile"
}

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

# Back up existing regular file if different
if (Test-Path $TargetFile) {
    $Item = Get-Item $TargetFile -Force
    if (-not ($Item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        $Backup = "$TargetFile.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item $TargetFile $Backup -Force
        Write-Host "Backed up existing config to $Backup"
    }
    Remove-Item $TargetFile -Force
}

# Try symlink first (auto-syncs local edits); fall back to copy if not permitted
try {
    New-Item -ItemType SymbolicLink -Path $TargetFile -Target $SourceFile -ErrorAction Stop | Out-Null
    Write-Host "Symlinked $TargetFile -> $SourceFile"
} catch {
    Copy-Item $SourceFile $TargetFile -Force
    Write-Host "Copied $SourceFile -> $TargetFile (enable Developer Mode or run as Admin for symlink auto-sync)"
}

# Validate JSON
Get-Content -Raw $TargetFile | ConvertFrom-Json | Out-Null
Write-Host "Done! Restart or refresh Antigravity > MCP Servers to apply."
