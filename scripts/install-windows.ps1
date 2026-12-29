# One-click installer for Windows clients: bootstraps git+LFS if missing,
# clones the pack into the Prism Launcher instances folder, pulls LFS files.
param(
  [string]$InstancesDir = $(if ($env:APPDATA) { Join-Path $env:APPDATA 'PrismLauncher\instances' } else { Join-Path $env:HOME '.local/share/PrismLauncher/instances' }),
  [switch]$NoPause
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'win-tools.ps1')
$tc = Get-AeronauticToolchain
$git = $tc.git

$repo   = 'https://github.com/frenzy42069/aeronautic-1.21.1.git'
$name   = 'aeronautic-1.21.1'

New-Item -ItemType Directory -Force -Path $InstancesDir | Out-Null
$target = Join-Path $InstancesDir $name

if (Test-Path (Join-Path $target '.git')) {
  Write-Host "Instance already present — updating instead."
  & (Join-Path $PSScriptRoot 'update-windows.ps1') -InstanceDir $target -NoPause:$NoPause
  exit $LASTEXITCODE
}

Write-Host "Cloning pack into $target (~800 MB + LFS binaries, once)..."
& $git clone $repo $target
Set-Location $target
Write-Host "Pulling LFS binaries..."
& $tc.lfs pull
Write-Host "Installed. Open Prism Launcher and launch 'aeronautic-1.21.1'."
if (-not $NoPause) { Read-Host 'Press Enter to close' }
