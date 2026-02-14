#!/bin/bash

echo "=========================================="
echo "  🚀 GitHub + Vercel 部署助手"
echo "=========================================="
echo ""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 检查 git
if ! command -v git &> /dev/null; then
    echo -e "${RED}❌ 未检测到 Git${NC}"
    echo "请安装 Git: https://git-scm.com/downloads"
    exit 1
fi

echo -e "${GREEN}✅ Git 已安装${NC}"

# 检查 GitHub 登录
echo ""
echo -e "${YELLOW}🔐 检查 GitHub 登录状态...${NC}"
git config --global user.name > /dev/null 2>&1
git config --global user.email > /dev/null 2>&1

if [ $? -ne 0 ]; then
    echo -e "${YELLOW}⚠️ 请配置 Git 用户信息${NC}"
    echo ""
    read -p "输入你的 GitHub 用户名: " github_username
    read -p "输入你的 GitHub 邮箱: " github_email
    
    git config --global user.name "$github_username"
    git config --global user.email "$github_email"
    echo -e "${GREEN}✅ Git 配置完成${NC}"
fi

# 检查是否已有仓库
if [ -d ".git" ]; then
    echo ""
    echo -e "${YELLOW}⚠️ 检测到已存在 Git 仓库${NC}"
    read -p "是否重新初始化? (y/n): " reinit
    if [ "$reinit" = "y" ]; then
        rm -rf .git
    else
        echo -e "${BLUE}使用现有仓库${NC}"
    fi
fi

# 初始化仓库
echo ""
echo -e "${YELLOW}📦 初始化 Git 仓库...${NC}"
git init
git add .
git commit -m "Initial commit: Bilingual Translator"

# 添加远程仓库
echo ""
echo -e "${YELLOW}🔗 配置远程仓库...${NC}"
echo ""
echo "请先在 GitHub 创建新仓库:"
echo -e "${BLUE}https://github.com/new${NC}"
echo ""
echo "仓库名称建议: translator 或 bilingual-translator"
echo ""
read -p "创建完成后，输入你的仓库地址 (例如: https://github.com/username/translator.git): " repo_url

# 验证 URL
if [[ ! $repo_url =~ ^https://github\.com/.*\.git$ ]]; then
    echo -e "${RED}❌ URL 格式不正确，请使用 https://github.com/用户名/仓库名.git 格式${NC}"
    exit 1
fi

git remote add origin "$repo_url"

# 推送到 GitHub
echo ""
echo -e "${YELLOW}⬆️ 推送到 GitHub...${NC}"
git branch -M main

# 尝试推送
if git push -u origin main; then
    echo ""
    echo -e "${GREEN}✅ 代码已推送到 GitHub！${NC}"
else
    echo ""
    echo -e "${RED}❌ 推送失败${NC}"
    echo "可能的解决方案:"
    echo "1. 检查 GitHub 仓库是否已创建"
    echo "2. 检查是否有权限（如果是私有仓库）"
    echo "3. 手动运行: git push -u origin main"
    exit 1
fi

# 提取仓库信息
repo_name=$(basename -s .git "$repo_url")
username=$(echo "$repo_url" | sed 's|https://github.com/||' | cut -d'/' -f1)

echo ""
echo "=========================================="
echo -e "${GREEN}🎉 GitHub 部分完成！${NC}"
echo "=========================================="
echo ""
echo "仓库地址: $repo_url"
echo ""
echo "接下来请完成 Vercel 部署:"
echo ""
echo "1. 访问: ${BLUE}https://vercel.com/new${NC}"
echo "2. 点击 ${YELLOW}'Import Git Repository'${NC}"
echo "3. 选择 ${GREEN}$username/$repo_name${NC}"
echo "4. 点击 ${YELLOW}'Import'${NC}"
echo "5. 直接点击 ${YELLOW}'Deploy'${NC}（使用默认配置即可）"
echo ""
echo "等待 1-2 分钟后，你会获得一个 .vercel.app 的域名！"
echo ""

# 询问是否打开浏览器
read -p "是否现在打开 Vercel 部署页面? (y/n): " open_browser
if [ "$open_browser" = "y" ]; then
    open "https://vercel.com/new"
fi

echo ""
echo "📌 后续更新代码只需运行:"
echo -e "${BLUE}git add . && git commit -m 'update' && git push${NC}"
echo ""
echo "Vercel 会自动重新部署！"
echo ""
