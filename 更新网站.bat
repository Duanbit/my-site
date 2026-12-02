@echo off
setlocal
cd /d "%~dp0"

echo ==========================================
echo   更新网站：构建 + 部署到 CloudBase
echo ==========================================
echo.

rem 补 PATH（双击运行时可能没有 Node 和 npm 全局目录）
where npm >nul 2>nul
if errorlevel 1 set "PATH=C:\Program Files\nodejs;%PATH%"
where tcb >nul 2>nul
if errorlevel 1 set "PATH=%APPDATA%\npm;%PATH%"

echo [1/2] 构建中...
call npm run build
if errorlevel 1 (
  echo.
  echo [失败] 构建出错，请把上面的报错发给我。
  pause
  exit /b 1
)

echo.
echo [2/2] 上传到 CloudBase...
call tcb hosting deploy dist / -e my-site-env-d5gtv879r8676d012
if errorlevel 1 (
  echo.
  echo [失败] 部署出错。
  echo 如果是登录过期，请先在本窗口执行：tcb login
  pause
  exit /b 1
)

echo.
echo ==========================================
echo   完成！等 1~3 分钟 CDN 生效
echo   https://my-site-env-d5gtv879r8676d012-1548775467.tcloudbaseapp.com/
echo ==========================================
pause