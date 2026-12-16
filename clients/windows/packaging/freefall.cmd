@echo off
chcp 65001 >nul
rem Freefall 中文版（开始菜单入口）。基于 Freefall（MIT，walidboulanouar/freefall）。
rem 先确认大脑在跑，没跑就在独立窗口启动；然后选模式，逐条输入任务。
rem 本文件以 UTF-8 保存，第二行 chcp 65001 让 cmd 正确显示中文。
setlocal EnableExtensions DisableDelayedExpansion
title Freefall 中文版
set "HERE=%~dp0"
set "CLIENT=%HERE%bin\freefall-windows.exe"

echo Freefall 中文版：用一句话让电脑替你操作。按两次 Esc 立刻停下。
echo.

"%CLIENT%" --fake >nul 2>&1
if not errorlevel 1 goto ready
echo 正在独立窗口启动 Freefall 大脑……
start "Freefall 大脑" /min "%HERE%freefall-brain.cmd"
for /l %%i in (1,1,60) do (
  timeout /t 1 /nobreak >nul
  "%CLIENT%" --fake >nul 2>&1 && goto ready
)
echo 一分钟内大脑没有响应。请打开任务栏上的「Freefall 大脑」窗口查看原因。
echo 常见原因：8765 端口被占用（如 Docker），或 Windows「智能应用控制」拦截了未签名文件。
pause
exit /b 1

:ready
echo 大脑已就绪（它在自己的窗口里运行，关掉那个窗口即停止）。
echo.
echo 选择模式：
echo   1  演示：只规划、显示会做什么，不点击也不打字（默认）
echo   2  后台真操作：只在你指定的程序窗口里点击和打字（例如 notepad）
set "MODE=1"
set /p "MODE=输入 1 或 2，直接回车选 1："
set "ARGS=--mode dry-run"
if not "%MODE%"=="2" goto ask
set "APP=notepad"
set /p "APP=只允许操作哪个程序？直接回车 = notepad："
set "ARGS=--mode background --private %APP% --seconds 60"
echo 提示：画面会发给模型，测试时请用空白窗口。
echo.

:ask
set "TASK="
set /p "TASK=要 Freefall 做什么？"
if not defined TASK goto ask
setlocal EnableDelayedExpansion
set "TASK=!TASK:"=!"
"!CLIENT!" !ARGS! --text "!TASK!"
endlocal
echo.
goto ask
