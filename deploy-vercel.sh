#!/bin/bash

echo "=========================================="
echo "  🚀 双语对照翻译器 - Vercel 一键部署"
echo "=========================================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check Node.js
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ 未检测到 Node.js${NC}"
    echo "请先安装: https://nodejs.org"
    exit 1
fi

echo -e "${GREEN}✅ Node.js 版本: $(node -v)${NC}"

# Check Vercel CLI
if ! command -v vercel &> /dev/null; then
    echo ""
    echo -e "${YELLOW}📦 正在安装 Vercel CLI...${NC}"
    npm install -g vercel
    if [ $? -ne 0 ]; then
        echo -e "${RED}❌ 安装失败${NC}"
        exit 1
    fi
fi

echo -e "${GREEN}✅ Vercel CLI 已安装${NC}"

# Check if logged in
echo ""
echo -e "${YELLOW}🔐 检查登录状态...${NC}"
vercel whoami > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo ""
    echo "请登录 Vercel（会打开浏览器）..."
    vercel login
fi

echo -e "${GREEN}✅ 已登录 Vercel${NC}"

# Install dependencies
echo ""
echo -e "${YELLOW}📦 安装依赖...${NC}"
npm install
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 依赖安装失败${NC}"
    exit 1
fi

echo -e "${GREEN}✅ 依赖安装完成${NC}"

# Deploy
echo ""
echo -e "${YELLOW}🚀 开始部署到 Vercel...${NC}"
echo ""

vercel --prod

if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo -e "${GREEN}🎉 部署成功！${NC}"
    echo "=========================================="
    echo ""
    echo "你的网站将在几分钟内上线"
    echo "请访问上面的链接查看"
    echo ""
    echo "📌 提示:"
    echo "  - 首次部署可能需要 1-2 分钟"
    echo "  - 之后每次更新代码后运行: vercel --prod"
    echo ""
else
    echo ""
    echo -e "${RED}❌ 部署失败${NC}"
    echo "请检查错误信息，或尝试:"
    echo "  1. 运行: vercel login"
    echo "  2. 重新运行此脚本"
    echo ""
fi
