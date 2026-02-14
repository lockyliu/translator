# 免费部署到公网 - Vercel 方案（推荐）

## 🚀 快速部署（3分钟完成）

### 方式一：使用 Vercel CLI（推荐）

```bash
# 1. 安装 Vercel CLI
npm install -g vercel

# 2. 登录 Vercel（会自动打开浏览器）
vercel login

# 3. 进入项目目录
cd /Users/sheeep/.openclaw/workspace

# 4. 部署
vercel --prod

# 完成！会得到类似 https://translator-xxxxx.vercel.app 的地址
```

### 方式二：GitHub + Vercel（自动部署）

```bash
# 1. 创建 GitHub 仓库
# 访问 https://github.com/new 创建新仓库

# 2. 上传代码到 GitHub
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/你的用户名/translator.git
git push -u origin main

# 3. 访问 https://vercel.com/new
# 4. 选择 GitHub 仓库
# 5. 点击 Deploy
# 6. 完成！自动获得 HTTPS 域名
```

---

## 🌐 部署后使用

部署成功后，你会获得类似这样的地址：
```
https://translator-abc123.vercel.app
```

**任何设备、任何地方**都可以通过该地址访问！

---

## 📋 部署前准备清单

确保以下文件已创建：

- [x] `bilingual-translator-v2.html` - 前端页面
- [x] `server.js` - 后端服务器
- [x] `package.json` - 依赖配置
- [x] `vercel.json` - Vercel 配置

---

## 🔧 配置文件说明

### package.json
```json
{
  "dependencies": {
    "express": "^4.18.2",
    "axios": "^1.6.0",
    "cors": "^2.8.5",
    "helmet": "^7.1.0",
    "compression": "^1.7.4"
  }
}
```

### vercel.json
```json
{
  "version": 2,
  "builds": [{ "src": "server.js", "use": "@vercel/node" }],
  "routes": [
    { "src": "/api/(.*)", "dest": "server.js" },
    { "src": "/(.*)", "dest": "server.js" }
  ]
}
```

---

## 🆓 Vercel 免费额度

| 资源 | 免费额度 |
|-----|---------|
| 部署次数 | 无限 |
| 带宽 | 100GB/月 |
| 函数执行时间 | 10秒/请求 |
| 函数并发 | 1000 |
| 自定义域名 | 支持 |

完全够用！

---

## 🔄 自动更新

使用 GitHub 集成后：
1. 修改本地代码
2. `git add . && git commit -m "更新"`
3. `git push`
4. Vercel 自动重新部署

---

## 🌍 其他免费部署方案

### 方案二：Netlify
```bash
npm install -g netlify-cli
netlify login
netlify deploy --prod
```

### 方案三：Railway
```bash
npm install -g @railway/cli
railway login
railway init
railway up
```

### 方案四：Render
1. 访问 https://dashboard.render.com
2. 新建 Web Service
3. 连接 GitHub 仓库
4. 自动部署

---

## ⚠️ 注意事项

1. **免费翻译源限制**
   - 可能有时不稳定
   - 建议注册自己的 API Key

2. **图片代理**
   - 部分网站图片可能加载失败（防盗链）
   - 这是正常现象

3. **函数执行时间**
   - Vercel 免费版限制 10 秒
   - 长文本翻译可能超时
   - 建议分段翻译

4. **自定义域名**（可选）
   - 在 Vercel 控制台添加自己的域名
   - 免费支持 HTTPS

---

## 🆘 常见问题

### Q: 部署失败怎么办？
```bash
# 检查依赖是否正确安装
rm -rf node_modules package-lock.json
npm install

# 重新部署
vercel --prod
```

### Q: 如何更新已部署的项目？
```bash
# 修改代码后
vercel --prod

# 或使用 Git
git add . && git commit -m "update"
git push
```

### Q: 如何删除部署？
```bash
vercel remove
```

### Q: 免费版有什么限制？
- 10秒执行时间限制（翻译大段文字可能超时）
- 100GB/月 流量（一般够用）
- 如需更长执行时间，考虑付费或换其他平台

---

## 📞 需要帮助？

- Vercel 文档：https://vercel.com/docs
- 项目 GitHub：https://github.com/vercel/vercel
