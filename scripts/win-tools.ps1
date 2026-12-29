# Resolves git.exe + git-lfs.exe for Windows clients.
# Uses system copies when present; otherwise downloads portable builds into
# %LOCALAPPDATA%\aeronautic-tools (no admin rights required).
$script:MinGitVersion = 'v2.47.0.windows.1'
$script:LfsVersion    = '3.8.1'

function Get-AeronauticToolchain {
  $base = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $env:HOME '.local/share' }
  $tools = Join-Path $base 'aeronautic-tools'
  New-Item -ItemType Directory -Force -Path $tools | Out-Null

  # --- git ---
  $git = (Get-Command git.exe -ErrorAction SilentlyContinue).Source
  if (-not $git) { $git = (Get-Command git -ErrorAction SilentlyContinue).Source }
  if (-not $git) {
    $ver   = $script:MinGitVersion -replace '^v', '' -replace '\.windows\.\d+$', ''
    $mg    = Join-Path $tools "mingit-$ver"
    if (-not (Test-Path (Join-Path $mg 'cmd\git.exe'))) {
      Write-Host "Downloading portable Git (~47 MB, once)..."
      $zip = Join-Path $tools 'mingit.zip'
      Invoke-WebRequest -Uri "https://github.com/git-for-windows/git/releases/download/$script:MinGitVersion/MinGit-$ver-64-bit.zip" -OutFile $zip
      Expand-Archive -Path $zip -DestinationPath $mg -Force
    }
    $git = Join-Path $mg 'cmd\git.exe'
  }

  # --- git-lfs ---
  $lfs = (Get-Command git-lfs.exe -ErrorAction SilentlyContinue).Source
  if (-not $lfs) { $lfs = (Get-Command git-lfs -ErrorAction SilentlyContinue).Source }
  if (-not $lfs) {
    $ld = Join-Path $tools "git-lfs-$script:LfsVersion"
    if (-not (Test-Path (Join-Path $ld 'git-lfs.exe'))) {
      Write-Host "Downloading Git LFS (~15 MB, once)..."
      $zip = Join-Path $tools 'git-lfs.zip'
      Invoke-WebRequest -Uri "https://github.com/git-lfs/git-lfs/releases/download/v$($script:LfsVersion)/git-lfs-windows-amd64-v$($script:LfsVersion).zip" -OutFile $zip
      Expand-Archive -Path $zip -DestinationPath $ld -Force
    }
    $lfs = Join-Path $ld 'git-lfs.exe'
  }
  # Register smudge/clean filters so clones/pulls materialize LFS files.
  & $lfs install 2>$null | Out-Null

  return @{ git = $git; lfs = $lfs }
}
