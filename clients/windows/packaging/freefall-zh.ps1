# Freefall 中文版（开始菜单入口，由 freefall.cmd 调用）。基于 Freefall（MIT，walidboulanouar/freefall）。
# 先确认大脑在跑，没跑就在独立窗口启动；然后选模式，逐条输入任务。
$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Host.UI.RawUI.WindowTitle = "Freefall 中文版"
$Here = $PSScriptRoot
$Client = Join-Path $Here "bin\freefall-windows.exe"
$Brain = Join-Path $Here "freefall-brain.cmd"

function Test-Brain {
  # --fake：假后端，不装输入钩子、不截屏；不带 --text 时只连一下，大脑在就返回 0。
  & $Client --fake *> $null
  return ($LASTEXITCODE -eq 0)
}

Write-Host "Freefall 中文版：用一句话让电脑替你操作。按两次 Esc 立刻停下。"
Write-Host ""

if (-not (Test-Brain)) {
  Write-Host "正在独立窗口启动 Freefall 大脑……"
  Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "`"$Brain`"" -WindowStyle Minimized
  $ok = $false
  for ($i = 0; $i -lt 60; $i++) {
    Start-Sleep -Seconds 1
    if (Test-Brain) { $ok = $true; break }
  }
  if (-not $ok) {
    Write-Host "一分钟内大脑没有响应。请打开任务栏上最小化的大脑窗口查看原因。"
    Write-Host "常见原因：8765 端口被占用（如 Docker），或 Windows「智能应用控制」拦截了未签名文件。"
    exit 1
  }
}

Write-Host "大脑已就绪（它在自己的窗口里运行，关掉那个窗口即停止）。"
Write-Host ""
Write-Host "选择模式："
Write-Host "  1  演示：只规划、显示会做什么，不点击也不打字（默认）"
Write-Host "  2  后台真操作：只在你指定的程序窗口里点击和打字（例如 notepad）"
$Mode = Read-Host "输入 1 或 2，直接回车选 1"
$ModeArgs = @("--mode", "dry-run")
if ($Mode.Trim() -eq "2") {
  $App = (Read-Host "只允许操作哪个程序？直接回车 = notepad").Trim()
  if (-not $App) { $App = "notepad" }
  $ModeArgs = @("--mode", "background", "--private", $App, "--seconds", "60")
  Write-Host "提示：画面会发给模型，测试时请用空白窗口。"
}
Write-Host ""

while ($true) {
  $Task = Read-Host "要 Freefall 做什么？"
  # 去掉引号，让任务始终是一个参数。
  $Task = $Task.Replace('"', '').Trim()
  if (-not $Task) { continue }
  & $Client @ModeArgs --text $Task
  Write-Host ""
}
