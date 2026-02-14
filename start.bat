@echo off
chcp 65001 > nul
echo ==========================================
echo   双语对照翻译器 - 快速启动脚本
echo   Bilingual Translator Quick Start
echo ==========================================
echo.

REM Check if Node.js is installed
node -v > nul 2>&1
if errorlevel 1 (
    echo ❌ 未检测到 Node.js，请先安装:
    echo    https://nodejs.org (建议 v18+)
    pause
    exit /b 1
)

echo ✅ Node.js 版本: 
node -v
echo.

REM Check if dependencies are installed
if not exist "node_modules" (
    echo 📦 正在安装依赖...
    npm install
    if errorlevel 1 (
        echo ❌ 依赖安装失败
        pause
        exit /b 1
    )
    echo ✅ 依赖安装完成
) else (
    echo ✅ 依赖已安装
)

echo.
echo 🚀 启动服务器...
echo.

node server.js
