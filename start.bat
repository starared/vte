@echo off
setlocal
chcp 65001 >nul
echo ========================================
echo   VTE - Multi-backend LLM API Gateway
echo ========================================
echo.

:: 检查 Go 是否安装
where go >nul 2>nul
if errorlevel 1 (
    echo [提示] 未检测到 Go，正在自动安装...
    winget install GoLang.Go --silent --accept-package-agreements --accept-source-agreements
    if errorlevel 1 (
        echo [错误] 自动安装失败，请手动安装 Go 1.26.11+
        echo 下载地址: https://go.dev/dl/
        pause
        exit /b 1
    )
    echo [提示] Go 安装完成，请关闭此窗口并重新运行 start.bat
    pause
    exit /b 0
)

:: 检查 Node.js 是否安装
where node >nul 2>nul
if errorlevel 1 (
    echo [提示] 未检测到 Node.js，正在自动安装...
    winget install OpenJS.NodeJS.LTS --silent --accept-package-agreements --accept-source-agreements
    if errorlevel 1 (
        echo [错误] 自动安装失败，请手动安装 Node.js 22.x（至少 22.18）或 24.11 及以上版本
        echo 下载地址: https://nodejs.org/
        pause
        exit /b 1
    )
    echo [提示] Node.js 安装完成，请关闭此窗口并重新运行 start.bat
    pause
    exit /b 0
)

echo [1/3] 构建前端...
cd /d "%~dp0frontend" || exit /b 1
call npm ci --prefer-offline --engine-strict
if errorlevel 1 exit /b 1
call npm run build
if errorlevel 1 exit /b 1

echo [2/3] 构建后端...
cd /d "%~dp0backend" || exit /b 1
go build -mod=readonly -o vte.exe .
if errorlevel 1 exit /b 1

:: 启动
echo [3/3] 启动服务...
echo.
echo ========================================
echo   VTE 已启动
echo   访问地址: http://127.0.0.1:8050
echo   管理员: admin；初始密码见启动日志或 ADMIN_PASSWORD
echo   按 Ctrl+C 停止服务
echo ========================================
echo.

.\vte.exe
exit /b %errorlevel%
