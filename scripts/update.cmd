@echo off
rem Windows launcher for scripts/update.sh — run from cmd.exe or double-click.
rem Requires Git for Windows (ships git, bash and git-lfs).
setlocal
where bash >nul 2>nul
if errorlevel 1 (
  echo bash not found on PATH.
  echo Install Git for Windows, then re-run this file,
  echo or open Git Bash and run: bash scripts/update.sh
  exit /b 1
)
bash "%~dp0update.sh"
exit /b %errorlevel%
