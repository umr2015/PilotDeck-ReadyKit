# PilotDeck ReadyKit 表单提交包

> 用途：报名表和作品登记表复制粘贴。  
> 注意：个人信息、收货信息、截图、作品公开链接需要提交前手动补齐。

## 一、报名表

报名链接：

```text
https://modelbest.feishu.cn/share/base/form/shrcnCxjOqlP1vtd9Q6Cawy9Ddb
```

### 个人信息

```text
称呼 / 昵称：<填写你的昵称>
联系邮箱：<填写你的邮箱>
手机号：<如表单要求则填写>
微信号：<如表单要求则填写>
```

### 参赛方向

```text
参赛赛道：赛道一：部署赛道 —— 极客部署与生态拓展
发布平台：GitHub、知乎 / 掘金、B 站 / 小红书
作品形式：Windows + Docker 部署工具包、技术文档、演示录屏
```

### 作品方向

```text
PilotDeck ReadyKit：面向 Windows 用户的 Docker 一键部署与验证包。作品提供 PowerShell 启动脚本、健康检查脚本、OpenAI 兼容模型配置模板、Windows Docker 教程、本地模型接入说明和排错指南，解决 Windows 原生依赖编译、Docker / WSL2 配置、模型 provider、端口健康检查、代理和重启恢复等实际问题，让新用户可以从 0 到可运行、可检查、可复现地体验 PilotDeck。
```

### GitHub Star 截图

```text
<上传你给 OpenBMB/PilotDeck 点 Star 的截图>
```

## 二、作品登记表

作品登记链接：

```text
https://modelbest.feishu.cn/share/base/form/shrcnDus5xISUT4uRAfPjpUhVtc
```

### 个人信息

```text
称呼 / 昵称：<填写你的昵称>
微信号：<填写你的微信号>
联系邮箱：<填写你的邮箱>
收货信息：<姓名、手机号、省市区、详细地址。只在官方登记表中填写，不要写入公开仓库。>
```

### 作品标题

```text
PilotDeck ReadyKit：把 Windows 用户从 0 带到可验证运行的 Docker 部署包
```

### 参赛赛道

```text
赛道一：部署赛道 —— 极客部署与生态拓展
```

### 作品摘要

```text
PilotDeck 的官方安装路径对 macOS / Linux 友好，但 Windows 用户容易被 Docker、WSL2、Node 原生模块、模型配置和端口健康检查卡住。本作品提供一套 Windows + Docker ReadyKit：PowerShell 一键启动脚本、健康检查脚本、环境变量模板、完整 pilotdeck.yaml 示例、Windows Docker 部署教程、本地模型接入说明和排错指南。它不仅让 PilotDeck 能跑起来，还把智能路由、白盒记忆、Always-on 的配置关系解释清楚，让新用户可以验证运行状态、定位错误并复用到自己的工作空间。
```

### 实测验收说明

```text
本作品已在 Windows + Docker Desktop + WSL2 backend 环境完成实测。Docker Desktop 程序与 WSL 数据目录均放在 D 盘；ReadyKit Compose 配置已通过 docker compose config --quiet 解析验证；PilotDeck 容器可正常启动并暴露 http://localhost:3001；/health 返回 ok；容器内 pilotdeck.yaml 已生成 DeepSeek OpenAI 兼容 provider 配置，模型为 deepseek/deepseek-chat。过程中也实测了 Ollama MiniCPM5-1B 本地模型路线，但因当前 PilotDeck 任务链路需要 tool calling，而该 Ollama 模型返回 does not support tools，最终将参赛演示链路切换到 DeepSeek API，保证可用性和复现稳定性。
```

### 技术亮点

```text
1. 独立 Docker Compose：避免官方 Compose 的本地 YAML 挂载与环境变量自动配置冲突。
2. PowerShell 一键启动：检查 Docker、生成 .env.local、启动容器并提示访问地址。
3. 可验证运行：提供 verify-pilotdeck.ps1，检查容器状态、/health、端口和最近日志。
4. Compose 解析实测：使用 docker compose config --quiet 验证配置，不泄露 API Key。
5. 模型 provider 工程取舍：记录 Ollama MiniCPM5-1B 的 tool calling 限制，并提供 DeepSeek API fallback。
6. Windows 真实排错沉淀：覆盖 Docker Desktop、WSL2、D 盘数据、代理、端口、重启恢复、本地模型服务不可达等问题。
7. 解释 PilotDeck 核心能力：把白盒记忆、智能路由、Always-on 和 WorkSpace 隔离写入默认文档。
```

### 作品链接

```text
GitHub 仓库 / 分支链接：<填写公开可访问链接>
技术博客链接：<填写知乎 / 掘金 / GitHub README 链接>
演示视频链接：<填写 B 站 / 小红书 / 网盘 / GitHub Release 链接>
```

### 作品截图建议

```text
1. contest/pilotdeck-readykit 目录截图。
2. docker compose config --quiet 通过截图。
3. verify-pilotdeck.ps1 输出 Health check passed 截图。
4. 浏览器打开 http://localhost:3001 的截图。
5. PilotDeck 中发送消息并返回的截图。
6. 容器内 pilotdeck.yaml 脱敏配置截图，API Key 必须打码。
```

## 三、提交前检查

```text
[ ] GitHub Star 截图已准备。
[ ] 作品代码已推到公开链接。
[ ] .env.local 未提交。
[ ] API Key 没有出现在截图、README、博客或视频中。
[ ] 作品截图能证明 localhost:3001 可运行。
[ ] 录屏或截图能证明模型链路可用。
[ ] 报名表已提交。
[ ] 作品登记表已提交。
```

