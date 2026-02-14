# 双语对照翻译器部署指南

## 方案一：静态托管（最简单）

### 1. GitHub Pages 部署
```bash
# 创建 GitHub 仓库
git init
git add bilingual-translator-v2.html
git commit -m "Initial commit"
git remote add origin https://github.com/yourusername/bilingual-translator.git
git push -u origin main

# 在 GitHub 仓库设置中启用 Pages
# Settings → Pages → Source → Deploy from a branch → main → / (root)
```

### 2. Vercel 部署（推荐）
```bash
# 安装 Vercel CLI
npm install -g vercel

# 部署
vercel --prod
```

### 3. Netlify 部署
```bash
# 安装 Netlify CLI
npm install -g netlify-cli

# 部署
netlify deploy --prod --dir .
```

---

## 方案二：Node.js 后端服务器（解决 CORS）

### 1. 安装依赖
```bash
npm init -y
npm install express axios cors helmet compression
```

### 2. 创建服务器文件 `server.js`
```javascript
const express = require('express');
const axios = require('axios');
const cors = require('cors');
const helmet = require('helmet');
const compression = require('compression');
const path = require('path');
const fs = require('fs');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(helmet({
  contentSecurityPolicy: false,
}));
app.use(cors());
app.use(compression());
app.use(express.json({ limit: '10mb' }));
app.use(express.static('.'));

// Proxy endpoint for fetching web content
app.get('/api/fetch', async (req, res) => {
  const { url } = req.query;
  if (!url) {
    return res.status(400).json({ error: 'URL is required' });
  }

  try {
    const response = await axios.get(url, {
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
      },
      timeout: 10000
    });
    res.send(response.data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Proxy image endpoint
app.get('/api/image', async (req, res) => {
  const { url } = req.query;
  if (!url) {
    return res.status(400).json({ error: 'URL is required' });
  }

  try {
    const response = await axios.get(url, {
      responseType: 'stream',
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
      },
      timeout: 10000
    });
    
    res.set('Content-Type', response.headers['content-type']);
    response.data.pipe(res);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Translation proxy endpoints
app.post('/api/translate/libretranslate', async (req, res) => {
  const services = [
    'https://libretranslate.de/translate',
    'https://translate.fedilab.app/translate',
    'https://libretranslate.pussthecat.org/translate'
  ];

  for (const service of services) {
    try {
      const response = await axios.post(service, req.body, {
        headers: { 'Content-Type': 'application/json' },
        timeout: 10000
      });
      return res.json(response.data);
    } catch (e) {
      continue;
    }
  }
  
  res.status(503).json({ error: 'All translation services unavailable' });
});

// AI Translation proxy
app.post('/api/translate/ai', async (req, res) => {
  const { endpoint, model, messages, apiKey } = req.body;
  
  try {
    const isAnthropic = endpoint.includes('anthropic');
    
    let response;
    if (isAnthropic) {
      response = await axios.post(endpoint, {
        model,
        max_tokens: 4096,
        messages
      }, {
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
          'anthropic-version': '2023-06-01'
        },
        timeout: 60000
      });
    } else {
      response = await axios.post(endpoint, {
        model,
        messages,
        temperature: 0.3
      }, {
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${apiKey}`
        },
        timeout: 60000
      });
    }
    
    res.json(response.data);
  } catch (error) {
    res.status(error.response?.status || 500).json({
      error: error.response?.data || error.message
    });
  }
});

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
  console.log(`Open http://localhost:${PORT}/bilingual-translator-v2.html to use the app`);
});
```

### 3. 修改前端使用后端代理

更新 `bilingual-translator-v2.html` 中的 CORS 代理地址：

```javascript
// 将 CORS_PROXIES 改为使用自己的后端
const CORS_PROXIES = [
  url => `/api/fetch?url=${encodeURIComponent(url)}`
];

// 图片代理
const IMAGE_PROXY = url => `/api/image?url=${encodeURIComponent(url)}`;

// 翻译代理
async function translateWithLibreTranslate(text) {
  const response = await fetch('/api/translate/libretranslate', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      q: text.substring(0, 3000),
      source: 'en',
      target: 'zh',
      format: 'text'
    })
  });
  // ...
}
```

### 4. 启动服务器
```bash
node server.js
```

服务器将在 http://localhost:3000 启动

---

## 方案三：Docker 部署

### 1. 创建 Dockerfile
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install --production

COPY . .

EXPOSE 3000

CMD ["node", "server.js"]
```

### 2. 创建 docker-compose.yml
```yaml
version: '3.8'

services:
  translator:
    build: .
    ports:
      - "3000:3000"
    restart: unless-stopped
```

### 3. 构建并运行
```bash
docker-compose up -d
```

---

## 方案四：内网穿透（快速共享给其他人）

### 使用 ngrok
```bash
# 安装 ngrok
brew install ngrok  # macOS
# 或从 https://ngrok.com/download 下载

# 启动本地服务器
node server.js

# 开启内网穿透
ngrok http 3000

# 会得到一个公网地址，如 https://xxxx.ngrok.io
# 把这个地址分享给其他人即可使用
```

### 使用 Cloudflare Tunnel（免费、推荐）
```bash
# 安装 cloudflared
brew install cloudflared  # macOS

# 登录
cloudflared tunnel login

# 创建隧道
cloudflared tunnel create translator

# 运行隧道
cloudflared tunnel run --url http://localhost:3000 translator
```

---

## 方案五：VPS 云服务器部署

### 1. 购买 VPS（推荐）
- DigitalOcean: https://www.digitalocean.com
- Vultr: https://www.vultr.com
- 阿里云/腾讯云

### 2. 部署脚本
```bash
# SSH 登录服务器
ssh root@your-server-ip

# 安装 Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# 克隆代码
git clone https://github.com/yourusername/bilingual-translator.git
cd bilingual-translator

# 安装依赖
npm install

# 使用 PM2 启动
npm install -g pm2
pm2 start server.js --name translator
pm2 startup
pm2 save

# 配置 Nginx 反向代理
sudo apt-get install nginx
sudo nano /etc/nginx/sites-available/translator
```

### 3. Nginx 配置
```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/translator /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx

# 配置 HTTPS (Let's Encrypt)
sudo apt-get install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

---

## 快速开始

### 最简单的部署（推荐新手）

```bash
# 1. 保存上面的 server.js
# 2. 运行以下命令：

npm init -y
npm install express axios cors helmet compression
node server.js

# 3. 访问 http://localhost:3000
# 4. 同网络下的其他设备访问 http://你的IP:3000
```

查看本机 IP：
```bash
# macOS/Linux
ifconfig | grep "inet "

# Windows
ipconfig
```

---

## 注意事项

1. **API Key 安全**：如果使用 AI 翻译，建议在后端配置 API Key，不要暴露在前端
2. **HTTPS**：公网部署建议使用 HTTPS
3. **速率限制**：生产环境建议添加速率限制防止滥用
4. **日志**：生产环境建议配置日志记录

## 相关文件

- `bilingual-translator-v2.html` - 前端页面
- `server.js` - Node.js 后端
- `Dockerfile` - Docker 配置
- `docker-compose.yml` - Docker Compose 配置
