---
title: 把个人网站部署到国内：CloudBase + Cloudflare 双线踩坑记录
date: 2026-12-03
tags: [建站, 部署, 踩坑]
summary: 同一天里踩了三个坑：workers.dev 被墙、tar 打包反斜杠导致部署失败、国内站忘了重新部署。
---

## 背景

想做一个简历 + 项目 + 博客的个人网站，要求：国内能打开、免费、以后好维护。

选型：Astro 生成静态站，同时部署到两个平台。

| 平台 | 用途 | 访问 |
|---|---|---|
| Cloudflare Workers | 海外备用 | 国内需代理 |
| 腾讯云 CloudBase | 国内正式 | 国内直连 |

## 坑一：workers.dev 国内打不开

Cloudflare 部署很顺利，日志显示成功：

```
✨ Success! Build completed.
https://my-site.xxxxx.workers.dev
```

但国内直连访问返回 `000`，curl 也超时。查下来不是部署问题，是 `*.workers.dev` 在国内基本不可达。

**结论**：海外站只能作为备用，简历上要写国内地址。

## 坑二：tar 打的 zip 部署失败

把构建产物 `dist` 压成 zip 上传 CloudBase，部署日志报错：

```
warning: code.zip appears to use backslashes as path separators
Finished, code: 1
```

原因：Windows 的 `tar -a -c -f` 生成 zip 时，路径分隔符用了反斜杠，Linux 上的 unzip 报警告并返回退出码 1，平台判定部署失败。

**解决**：用 Python 的 `zipfile` 打包，强制使用正斜杠：

```python
import os, zipfile
src = "dist"
with zipfile.ZipFile("site.zip", "w", zipfile.ZIP_DEFLATED) as z:
    for root, dirs, files in os.walk(src):
        for f in files:
            full = os.path.join(root, f)
            z.write(full, os.path.relpath(full, src).replace("\\", "/"))
```

## 坑三：国内站忘了重新部署

Cloudflare 连着 GitHub，push 后自动构建，新文章立刻就有了。

CloudBase 是手动上传，文章加完只 push 了 GitHub，忘了重新部署，结果国内站少一篇。

**教训**：国内站必须单独部署，所以写了一个一键脚本：

```bat
git push        :: 触发 Cloudflare
npm run build   :: 构建
tcb hosting deploy dist / -e 环境ID   :: 更新 CloudBase
```

现在双击一下，两个站一起更新。

## 总结

| 问题 | 原因 | 解决 |
|---|---|---|
| 海外站打不开 | workers.dev 被墙 | 只作备用，国内用 CloudBase |
| 部署失败 | zip 用了反斜杠 | Python 打包，正斜杠 |
| 国内站缺文章 | 忘了手动部署 | 一键脚本，push + build + deploy |

**体会**：部署这件事，重点不是“能传上去”，而是“每次都能稳定传上去”。把流程脚本化，比记命令可靠得多。
