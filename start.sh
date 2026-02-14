#!/bin/bash

echo "=========================================="
echo "  双语对照翻译器 - 快速启动脚本"
echo "  Bilingual Translator Quick Start"
echo "=========================================="
echo ""

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "❌ 未检测到 Node.js，请先安装:"
    echo "   https://nodejs.org (建议 v18+)"
    exit 1
fi

echo "✅ Node.js 版本: $(node -v)"
echo ""

# Check if dependencies are installed
if [ ! -d "node_modules" ]; then
    echo "📦 正在安装依赖..."
    npm install
    if [ $? -ne 0 ]; then
        echo "❌ 依赖安装失败"
        exit 1
    fi
    echo "✅ 依赖安装完成"
else
    echo "✅ 依赖已安装"
fi

echo ""
echo "🚀 启动服务器..."
echo ""

node server.js
