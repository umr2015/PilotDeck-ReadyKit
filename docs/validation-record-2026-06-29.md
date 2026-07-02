# PilotDeck ReadyKit 本机验收记录

> 验收日期：2026-06-29  
> 验收环境：Windows + Docker Desktop + WSL2 backend  
> 项目路径：`D:\MiniCPM\PilotDeck`  
> ReadyKit 路径：`D:\MiniCPM\PilotDeck\contest\pilotdeck-readykit`

## 目标

验证 ReadyKit 在 Windows 机器上可以完成以下闭环：

1. Docker Desktop 可用，PilotDeck 容器可启动。
2. `docker compose config` 可以解析 ReadyKit Compose 配置。
3. 浏览器可打开 `http://localhost:3001`。
4. `/health` 返回正常状态。
5. 容器内配置已切换到支持 tool calling 的 DeepSeek OpenAI 兼容接口。
6. 重启电脑后可以恢复服务，不依赖 C 盘 Docker 数据目录。

## 当前部署状态

- Docker Desktop 安装目录：`D:\Docker\Docker`
- Docker WSL 数据目录：`D:\Docker\wsl`
- PilotDeck URL：`http://localhost:3001`
- PilotDeck 容器：`pilotdeck-readykit-pilotdeck-1`
- Compose 文件：`contest/pilotdeck-readykit/docker-compose.readykit.yml`
- 环境变量文件：`contest/pilotdeck-readykit/.env.local`
- 模型 provider：`deepseek`
- 主模型：`deepseek/deepseek-chat`
- 轻模型 / judge：`deepseek/deepseek-chat`
- API URL：`https://api.deepseek.com/v1`

`.env.local` 中包含真实 API Key，不应提交或公开展示。

## 实测命令

### Compose 配置解析

```powershell
docker compose `
  -f .\contest\pilotdeck-readykit\docker-compose.readykit.yml `
  --env-file .\contest\pilotdeck-readykit\.env.local `
  config --quiet
```

结果：命令退出码为 `0`，无解析错误。使用 `--quiet` 是为了避免把真实 API Key 输出到终端或文档中。

### 容器状态

```powershell
docker ps --filter name=pilotdeck-readykit-pilotdeck-1
```

结果：容器处于 `Up` 状态，端口映射为 `0.0.0.0:3001->3001/tcp`。

### 健康检查

```powershell
curl.exe --noproxy "*" -sS http://127.0.0.1:3001/health
curl.exe --noproxy "*" -sS http://localhost:3001/health
```

结果：

```json
{"status":"ok","installMode":"npm"}
```

### ReadyKit 自检脚本

```powershell
.\contest\pilotdeck-readykit\scripts\verify-pilotdeck.ps1
```

结果：`Health check passed: http://localhost:3001/health`。

### 容器内配置核验

```powershell
docker exec pilotdeck-readykit-pilotdeck-1 sh -lc `
  'sed -n "1,90p" /root/.pilotdeck/pilotdeck.yaml | sed -E "s/apiKey: .*/apiKey: <REDACTED>/"'
```

结果：`agent.model`、`router.scenarios.default`、`router.tokenSaver.judge` 均指向 `deepseek/deepseek-chat`，provider URL 为 `https://api.deepseek.com/v1`。

## 已排除的问题

### Docker 命令不可用

原因不是 PilotDeck 问题，而是本机当时没有可用的 Docker Desktop / Docker CLI。已安装 Docker Desktop，并确认 Docker daemon 正常响应。

### Chocolatey 安装失败

`choco install docker-desktop` 在下载 Docker Desktop MSI 时失败，属于远端下载链路问题。最终采用 Docker Desktop 安装包方式安装，并把程序和 WSL 数据放到 D 盘。

### WSL 未安装

Docker Desktop 报 `WSL not installed` 后，已启用 WSL 功能并重启系统。后续 Docker Desktop 使用 WSL2 backend 正常运行。

### Ollama MiniCPM5-1B 不支持 tools

本地 Ollama 已拉取 `hf.co/openbmb/MiniCPM5-1B-GGUF:Q4_K_M` 并创建 `minicpm5-1b-chat` 别名，但 PilotDeck 对话需要 OpenAI tool calling。Ollama MiniCPM 路径返回 `does not support tools`，因此比赛演示链路切换为 DeepSeek API。

### 重启后 localhost 打不开

重启后 Docker Desktop 未自动完全恢复，启动 Docker Desktop 并启动容器后恢复。当前 `localhost:3001` 和 `127.0.0.1:3001` 均可访问。

### WSL localhost 代理警告

警告内容：

```text
wsl: 检测到 localhost 代理配置，但未镜像到 WSL。NAT 模式下的 WSL 不支持 localhost 代理。
```

这是 WSL 对 Windows 本机代理的提示，不是 PilotDeck 容器故障。Windows 代理绕过列表已包含 `<local>;localhost;127.0.0.1;::1`，浏览器访问 PilotDeck 不应走代理。

## 推荐演示脚本

1. 打开 `http://localhost:3001`，展示 PilotDeck UI 可访问。
2. 运行 `verify-pilotdeck.ps1`，展示健康检查通过。
3. 展示 `.env.local` 的字段名，但隐藏 API Key。
4. 展示容器内脱敏后的 `pilotdeck.yaml`，说明 DeepSeek OpenAI 兼容 provider 已生效。
5. 在 PilotDeck 里发送简单消息，展示会话能正常返回。
6. 说明本地 MiniCPM5-1B 已实测，但因 tool calling 不满足 PilotDeck 当前需求，最终采用 DeepSeek 作为稳定参赛方案。
7. 展示 ReadyKit 文档目录：Windows 部署、排错、本地模型、提交文案。

## 参赛表达重点

ReadyKit 不是单纯包装一个启动命令，而是把 Windows 用户真实会遇到的阻塞点串成一套可验证流程：

- Docker Desktop / WSL2 安装与 D 盘数据迁移。
- Compose 配置解析验证。
- 模型 provider 和 tool calling 兼容性验证。
- 本地模型尝试与云端 fallback 决策。
- 健康检查脚本和日志定位路径。
- Windows 代理、端口、重启恢复等排错经验沉淀。

