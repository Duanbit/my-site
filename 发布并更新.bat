@echo off
setlocal
cd /d "%~dp0"

where npm >nul 2>nul
if errorlevel 1 set "PATH=C:\Program Files\nodejs;%PATH%"
where tcb >nul 2>nul
if errorlevel 1 set "PATH=%APPDATA%\npm;%PATH%"

echo ==========================================
echo   发布：提交代码 + 构建 + 部署
echo ==========================================
echo.

set /p MSG=请输入本次更新说明（回车默认 "更新内容"）:
if "%MSG%"=="" set MSG=更新内容

echo.
echo [1/4] 提交到 GitHub...
git add .
git commit -m "%MSG%"
git push

echo.
echo [2/4] 构建...
call npm run build
if errorlevel 1 (
  echo [失败] 构建出错
  pause
  exit /b 1
)

echo.
echo [3/4] 部署到 CloudBase...
call tcb hosting deploy dist / -e my-site-env-d5gtv879r8676d012
if errorlevel 1 (
  echo [失败] 部署出错，可能需要 tcb login
  pause
  exit /b 1
)

echo.
echo [4/4] 完成！Cloudflare 会随 push 自动更新，CloudBase 已手动更新。
pause