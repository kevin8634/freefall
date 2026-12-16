@echo off
rem Freefall zh (the Start menu entry). cmd.exe cannot run a UTF-8 batch file
rem with Chinese text reliably (it re-reads the file at byte offsets and runs
rem fragments such as 't'), so this file stays ASCII and hands over to
rem freefall-zh.ps1, which Windows PowerShell reads as UTF-8 with a BOM.
setlocal EnableExtensions DisableDelayedExpansion
title Freefall
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0freefall-zh.ps1"
if errorlevel 1 pause
