# Self-contained updater for Windows clients — no Git Bash knowledge needed.
# Entry point: double-click Update-Aeronautic.cmd in the instance folder.
param(
  [string]$InstanceDir = (Split-Path -Parent $PSScriptRoot),
  [switch]$NoPause
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'win-tools.ps1')
$tc = Get-AeronauticToolchain
$git = $tc.git

Set-Location $InstanceDir
if (-not (Test-Path '.git')) {
  Write-Host "Not a git repository here — run Install-Aeronautic.cmd first."
  if (-not $NoPause) { Read-Host 'Press Enter to close' }
  exit 1
}

function Apply-Overrides {
  if (Test-Path 'minecraft\config-local') {
    Copy-Item -Path 'minecraft\config-local\*' -Destination 'minecraft\config\' -Recurse -Force
    Write-Host "Applied config-local overrides onto minecraft\config."
  }
}

& $git fetch --prune origin
$behind = (& $git rev-list --count 'HEAD..origin/main').Trim()

if ($behind -eq '0') {
  Write-Host "Already up to date."
  Apply-Overrides
  if (-not $NoPause) { Read-Host 'Press Enter to close' }
  exit 0
}

Write-Host "Updating: $behind new commit(s)..."
$stashed = $false
$dirty = & $git status --porcelain --untracked-files=no
if ($dirty) {
  Write-Host "Local changes to tracked files — stashing automatically."
  & $git stash push -m "auto-stash $(Get-Date -Format o)" | Out-Null
  $stashed = $true
}

& $git pull --ff-only
if ($LASTEXITCODE -ne 0) {
  Write-Host "Fast-forward failed (diverged) — merging."
  & $git pull --no-edit
  if ($LASTEXITCODE -ne 0) {
    Write-Host "Merge conflict — resolve manually, then run this updater again."
    if (-not $NoPause) { Read-Host 'Press Enter to close' }
    exit 1
  }
}

if ($stashed) {
  & $git stash pop
  if ($LASTEXITCODE -ne 0) {
    Write-Host "Stash pop conflicted — keeping remote defaults."
    & $git checkout -- . | Out-Null
    & $git stash drop | Out-Null
  }
}

if ((Test-Path '.gitattributes') -and (Select-String -Path '.gitattributes' -Pattern 'filter=lfs' -Quiet)) {
  Write-Host "Pulling changed LFS binaries..."
  & $tc.lfs pull
}

Apply-Overrides
Write-Host "Done — launch Prism Launcher."
if (-not $NoPause) { Read-Host 'Press Enter to close' }
