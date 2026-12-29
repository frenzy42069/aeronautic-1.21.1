@echo off
rem Double-click to update this instance from git (no Git Bash needed).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\update-windows.ps1" -InstanceDir "%~dp0."
