@echo off
setlocal
cd /d "%~dp0"

where npm >nul 2>nul
if errorlevel 1 set "PATH=C:\Program Files\nodejs;%PATH%"

echo 正在启动本地预览...
echo 浏览器打开： http://localhost:4321
echo 按 Ctrl+C 停止。
echo.
call npm run dev
pause