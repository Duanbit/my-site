# my-site · 个人网站

线上地址：https://my-site.214210106.workers.dev

在线简历 + 项目作品集 + 博客，基于 Astro 静态站。

## 开发

需要 Node.js 18+。

```powershell
npm install
npm run dev      # 本地预览 http://localhost:4321
npm run build    # 生成 dist/
npm run preview  # 预览构建结果
```

## 目录

```
src/
├─ data/profile.ts        个人资料（改这里）
├─ content/
│  ├─ projects/           项目文章（Markdown）
│  └─ blog/               博客文章（Markdown）
├─ layouts/Layout.astro   页面框架（导航、页脚、深色切换）
├─ pages/                 路由
└─ styles/global.css      全局样式
public/
├─ avatar.jpg             头像
└─ projects/              项目配图
```

## 写新文章

在 `src/content/blog/` 新建 `.md`：

```md
---
title: 文章标题
date: 2026-12-05
tags: [STM32, 调试]
summary: 一句话摘要
---

正文（Markdown）
```

项目同理，放在 `src/content/projects/`，字段见 `src/content/config.ts`。

## 部署到 Cloudflare Pages（免费）

1. 把本仓库推到 GitHub；
2. Cloudflare 控制台 → Workers & Pages → Create → Pages → Connect to Git；
3. 选择仓库，构建配置：
   - Framework preset：Astro
   - Build command：`npm run build`
   - Build output directory：`dist`
4. 保存并部署，得到 `https://<项目名>.pages.dev`。

以后每次 `git push` 自动重新部署。

## 备选

- Netlify Drop：把 `dist` 文件夹拖进 https://app.netlify.com/drop
- Vercel：导入仓库即可
- Gitee Pages：国内访问快，需实名

## 一键脚本

| 脚本 | 用途 | 怎么用 |
|---|---|---|
| `1-本地预览.bat` | 本地看效果 | 双击，浏览器打开 http://localhost:4321，Ctrl+C 停止 |
| `2-发布上线.bat` | 提交 + 构建 + 部署两个站 | 双击，输入更新说明，回车，等完成 |

> `2-发布上线.bat` 会：git push（触发 Cloudflare）→ npm run build → tcb deploy（CloudBase）。

日常流程：改内容 → 双击 `1-本地预览.bat` 检查 → 双击 `2-发布上线.bat` 上线。