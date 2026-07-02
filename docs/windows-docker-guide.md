# Windows + Docker 部署指南

## 适用读者

这份指南面向 Windows 用户，目标是避开原生 Node/C++ 编译链，把 PilotDeck 放进 Docker 里运行。

## 前置条件

1. Windows 10/11。
2. Docker Desktop 已安装并启动。
3. PowerShell 5+ 或 PowerShell 7。
4. 一个 OpenAI 兼容模型服务 API Key。

## 第一步：准备环境变量

复制模板：

```powershell
Copy-Item .\contest\pilotdeck-readykit\templates\.env.example .\contest\pilotdeck-readykit\.env.local
```

编辑：

```text
PILOTDECK_MODEL=openrouter/deepseek/deepseek-v4-flash
PILOTDECK_LIGHT_MODEL=openrouter/qwen/qwen3-8b
PILOTDECK_API_URL=https://openrouter.ai/api/v1
PILOTDECK_API_KEY=你的 API Key
```


也可以使用本地模型。例如 Ollama：

```text
PILOTDECK_MODEL=ollama/qwen2.5-coder:7b
PILOTDECK_LIGHT_MODEL=ollama/qwen2.5-coder:7b
PILOTDECK_API_URL=http://host.docker.internal:11434/v1
PILOTDECK_API_KEY=ollama
```

容器里访问宿主机本地服务必须使用 `host.docker.internal`，不能写 `localhost`。更多本地模型方案见 `docs/local-models.md`。
如果使用本机代理：

```text
PILOTDECK_PROXY=http://host.docker.internal:7890
```

## 第二步：启动

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\contest\pilotdeck-readykit\scripts\start-pilotdeck-docker.ps1
```

脚本会使用 `contest/pilotdeck-readykit/docker-compose.readykit.yml`，不会依赖官方 `docker-compose.yml` 中的本地 YAML 挂载。首次构建会较慢，因为需要安装 Node 依赖和构建 UI。

## 第三步：验证

```powershell
.\contest\pilotdeck-readykit\scripts\verify-pilotdeck.ps1
```

你应该看到：

```text
Health check passed: http://localhost:3001/health
```

浏览器打开：

```text
http://localhost:3001
```

## 第四步：体验核心能力

建议按下面顺序录屏或截图：

1. 创建 WorkSpace，证明项目隔离。
2. 发送一个简单任务，观察轻模型能处理的任务。
3. 发送一个复杂任务，让智能路由触发强模型或编排。
4. 查看路由统计文件，展示成本可追踪。
5. 打开记忆相关页面，展示白盒记忆可见。

## 停止服务

```powershell
docker compose -f .\contest\pilotdeck-readykit\docker-compose.readykit.yml down
```

## 重新构建

```powershell
.\contest\pilotdeck-readykit\scripts\start-pilotdeck-docker.ps1 -Rebuild
```
