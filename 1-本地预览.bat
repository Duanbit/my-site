@echo off
rem ============================================================
rem  1-本地预览.bat
rem  作用：在本地启动网站，改完先看效果，确认后再发布
rem  用法：双击本文件，浏览器打开 http://localhost:4321
rem  停止：在本窗口按 Ctrl + C
rem ============================================================
setlocal
cd /d "%~dp0"

where npm >nul 2>nul
if errorlevel 1 set "PATH=C:\Program Files\nodejs;%PATH%"

echo ==========================================
echo   本地预览
echo   浏览器打开： http://localhost:4321
echo   停止：按 Ctrl + C
echo ==========================================
echo.
call npm run dev
pause