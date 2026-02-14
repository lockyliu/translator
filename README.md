# 双语对照翻译器 | Bilingual Translator

一个支持网页翻译和段落对照的双语翻译工具，支持多种翻译源（免费/AI模型）。

## ✨ 功能特性

- 🌐 **网页翻译** - 输入网址即可翻译整个网页
- 📄 **本地文件** - 支持上传 HTML/TXT/Markdown 文件
- 🔄 **段落对照** - 左右对照，段落一一对应
- 🖱️ **同步高亮** - 点击左侧段落，右侧同步滚动高亮
- 🖼️ **图片保留** - 保留原文图片，支持悬停高亮
- 🤖 **多翻译源** - 支持免费翻译和 AI 模型

### 支持的翻译源

| 类型 | 翻译源 | 需要 API Key |
|-----|--------|-------------|
| 🆓 免费 | LibreTranslate | ❌ |
| 🆓 免费 | Google 翻译 | ❌ |
| 🤖 AI | Kimi (Moonshot) | ✅ |
| 🤖 AI | DeepSeek | ✅ |
| 🤖 AI | OpenAI | ✅ |
| 🤖 AI | Anthropic (Claude) | ✅ |
| 🤖 AI | 自定义 | ✅ |

## 🚀 快速开始

### 1. 直接打开（单机使用）
```bash
# 直接用浏览器打开 HTML 文件
open bilingual-translator-v2.html
```

### 2. 启动后端服务器（推荐，支持多设备访问）

#### macOS/Linux
```bash
# 方式一：使用启动脚本
chmod +x start.sh
./start.sh

# 方式二：手动启动
npm install
npm start
```

#### Windows
```cmd
# 双击 start.bat
# 或手动执行:
npm install
npm start
```

启动后：
- 本机访问: http://localhost:3000
- 局域网访问: http://你的IP:3000
- 其他设备在同一网络下即可访问

## 📦 文件说明

```
.
├── bilingual-translator-v2.html    # 前端页面（主程序）
├── server.js                        # Node.js 后端服务器
├── package.json                     # 项目配置
├── start.sh                         # macOS/Linux 启动脚本
├── start.bat                        # Windows 启动脚本
├── DEPLOY.md                        # 部署指南
└── README.md                        # 本文件
```

## 🔧 部署到公网

### 方案一：Vercel（最简单，免费）
```bash
npm install -g vercel
vercel --prod
```

### 方案二：Docker
```bash
docker build -t translator .
docker run -p 3000:3000 translator
```

### 方案三：VPS 云服务器
详见 [DEPLOY.md](./DEPLOY.md)

## 📝 使用指南

### 翻译网页
1. 输入网页地址（如：https://example.com/article）
2. 点击「加载」
3. 点击「翻译」
4. 等待翻译完成

### 翻译本地文件
1. 点击「本地文件」
2. 选择 HTML/TXT/Markdown 文件
3. 点击「翻译」

### 段落对照
- 点击左侧任意段落 → 右侧自动滚动到对应译文
- 选中左侧文字 → 右侧同步高亮

### 切换翻译源
1. 点击右上角 ⚙️ 设置
2. 选择翻译源
3. 填写 API Key（如需要）
4. 保存设置

## ⚠️ 注意事项

1. **API Key 安全**
   - 免费翻译源无需 API Key
   - AI 模型需要有效的 API Key
   - 建议在后端配置 API Key，不要暴露在前端

2. **网络要求**
   - 单机模式需要能访问外网（使用第三方 CORS 代理）
   - 后端模式需要服务器能访问翻译 API

3. **翻译限制**
   - 免费翻译源有速率限制
   - 建议长文分段翻译

## 🔗 获取 API Key

- **Kimi**: https://platform.moonshot.cn
- **DeepSeek**: https://platform.deepseek.com
- **OpenAI**: https://platform.openai.com
- **Anthropic**: https://console.anthropic.com

## 📄 License

MIT

## 🙏 致谢

- LibreTranslate 提供免费翻译服务
- CORS 代理服务支持跨域请求
