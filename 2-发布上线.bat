@echo off
rem ============================================================
rem  2-发布上线.bat
rem  作用：提交代码 + 构建 + 部署（国内 CloudBase + 海外 Cloudflare）
rem  用法：双击本文件，输入一句更新说明，回车，等待完成
rem ============================================================
setlocal
cd /d "%~dp0"

echo ==========================================
echo   发布上线（国内 + 海外）
echo ==========================================
echo.

where npm >nul 2>nul
if errorlevel 1 set "PATH=C:\Program Files\nodejs;%PATH%"
where tcb >nul 2>nul
if errorlevel 1 set "PATH=%APPDATA%\npm;%PATH%"

set /p MSG=请输入本次更新说明（回车默认 "更新内容"）:
if "%MSG%"=="" set MSG=更新内容

echo.
echo [1/4] 提交并推送 GitHub（触发 Cloudflare 自动部署）...
git add .
git diff --cached --quiet
if errorlevel 1 (
  git commit -m "%MSG%"
  git push
  if errorlevel 1 (
    echo.
    echo [警告] push 失败：Cloudflare 不会更新。
    echo        检查网络或代理后，重新双击本脚本即可。
  )
) else (
  echo 没有文件改动，跳过提交。
)

echo.
echo [2/4] 构建...
call npm run build
if errorlevel 1 (
  echo.
  echo [失败] 构建出错，请把上面的报错发给我。
  pause
  exit /b 1
)

echo.
echo [3/4] 部署国内站 CloudBase...
call tcb hosting deploy dist / -e my-site-env-d5gtv879r8676d012
if errorlevel 1 (
  echo.
  echo [失败] 部署出错。如果是登录过期，请先执行：tcb login
  pause
  exit /b 1
)

echo.
echo [4/4] 完成！
echo   国内站：https://my-site-env-d5gtv879r8676d012-1548775467.tcloudbaseapp.com/
echo   海外站：https://my-site.214210106.workers.dev （国内需代理）
echo   等 1~3 分钟 CDN 生效，急的话 Ctrl+F5。
pause