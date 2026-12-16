@echo off
rem Start the bundled Freefall brain on ws://127.0.0.1:8765 (loopback only).
rem Then, in another terminal: freefall-windows --text "..." [--private APP]
rem -I: isolated, so user site-packages, PYTHONPATH and PYTHONUSERBASE cannot load code into the brain.
rem zh fork: with no config file and ZHIPU_API_KEY set, default to Zhipu glm-4v-flash.
setlocal
set "DEFAULTS="
if not exist "%USERPROFILE%\.config\freefall\config.toml" if defined ZHIPU_API_KEY set "DEFAULTS=--provider zhipu:glm-4v-flash --decider local"
"%~dp0brain\python\python.exe" -I -B -m freefall.cli serve %DEFAULTS% %*
