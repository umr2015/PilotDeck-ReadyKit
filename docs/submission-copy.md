# 参赛提交文案

## 报名表字段

报名链接：

```text
https://modelbest.feishu.cn/share/base/form/shrcnCxjOqlP1vtd9Q6Cawy9Ddb
```

需要你手动补充：

- 称呼 / 昵称
- 联系邮箱
- PilotDeck GitHub Star 截图

推荐选择：

- 发布平台：GitHub、知乎
- 参赛赛道：赛道一：部署赛道 —— 极客部署与生态拓展

作品方向可填写：

```text
PilotDeck ReadyKit：面向 Windows 用户的 Docker 一键部署与验证包。作品会提供 PowerShell 启动脚本、健康检查脚本、OpenAI 兼容模型配置模板、Windows Docker 教程和排错指南，解决 Windows 原生依赖编译、配置复杂、启动后不可验证等实际问题，让新用户可以从 0 到可运行、可检查、可复现地体验 PilotDeck。
```

## 作品登记表字段

登记链接：

```text
https://modelbest.feishu.cn/share/base/form/shrcnDus5xISUT4uRAfPjpUhVtc
```

需要你手动补充：

- 称呼 / 昵称
- 微信号
- 收货信息
- 作品链接
- 作品截图
- GitHub 仓库主页链接

推荐选择：

- 参赛赛道：赛道一：部署赛道 —— 极客部署与生态拓展
- 发布平台：Github、知乎

## 作品标题

```text
PilotDeck ReadyKit：把 Windows 用户从 0 带到可验证运行的 Docker 部署包
```

## 作品摘要

```text
PilotDeck 的官方安装路径对 macOS / Linux 友好，但 Windows 用户容易被 Docker、WSL2、Node 原生模块、模型配置和端口健康检查卡住。本作品提供一套 Windows + Docker ReadyKit：PowerShell 一键启动脚本、健康检查脚本、环境变量模板、完整 pilotdeck.yaml 示例、部署教程和排错指南。它不仅让 PilotDeck 能跑起来，还把智能路由、白盒记忆、Always-on 的配置关系解释清楚，让新用户可以验证运行状态、定位错误并复用到自己的工作空间。
```

## 技术博客结构

```markdown
# PilotDeck ReadyKit：Windows 用户如何从 0 到可验证运行

> 官方 GitHub：https://github.com/OpenBMB/PilotDeck

## 我遇到的真实痛点

- 官方脚本主要面向 macOS / Linux。
- Windows 原生启动会遇到 node-pty、better-sqlite3、sharp、bcrypt 等原生依赖。
- 配置模型 Provider 和智能路由时，主模型、轻模型、Judge 模型容易混淆。
- 启动成功与否缺少统一验证路径。

## 我的解决方案

- 用 Docker 固化运行环境。
- 用 `.env.local` 管理主模型、轻模型、API URL、API Key、代理和端口。
- 用独立 Compose 文件绕开本地 YAML 挂载冲突，让环境变量自动配置路径稳定可复现。
- 用 PowerShell 脚本完成启动前检查和启动。
- 用健康检查脚本读取 `/health`、`docker compose ps` 和日志。

## ReadyKit 文件说明

列出 `contest/pilotdeck-readykit` 下的脚本、模板和文档。

## 实测步骤

1. 准备 Docker Desktop。
2. 填写 `.env.local`。
3. 运行 `start-pilotdeck-docker.ps1`。
4. 运行 `verify-pilotdeck.ps1`。
5. 浏览器打开 `http://localhost:3001`。

## PilotDeck 的真实差异

- WorkSpace 级隔离：多项目上下文不串味。
- 白盒记忆：记忆可见、可编辑、可回滚。
- 智能路由：简单任务走轻模型，复杂任务走强模型，并可统计成本。
- Always-on：用户离开后仍能做任务发现和落盘交付。

## 可复现链接

贴 GitHub 仓库或 PR 链接。
```

## B 站 / 小红书短文案

```text
我给 PilotDeck 做了一个 Windows + Docker ReadyKit。

解决的问题很朴素：很多 Windows 用户不是不想试 Agent OS，而是卡在 Docker、Node 原生依赖、模型配置和启动验证上。

这个包提供：
- PowerShell 一键启动
- 健康检查脚本
- OpenAI 兼容模型配置模板
- 智能路由 / 白盒记忆 / Always-on 配置说明
- Windows Docker 排错指南

PilotDeck 官方 GitHub：https://github.com/OpenBMB/PilotDeck
```
