# Troubleshooting

## Docker 没启动

现象：

```text
Cannot connect to the Docker daemon
```

处理：

1. 打开 Docker Desktop。
2. 等待左下角显示 Engine running。
3. 重新运行启动脚本。

## 系统找不到 docker 命令

现象：

```text
The term 'docker' is not recognized
```

原因通常是 Docker Desktop 未安装，或当前 shell 的 PATH 里没有 `docker.exe`。

本机实测诊断路径：

```powershell
Get-Command docker -ErrorAction SilentlyContinue
Test-Path 'C:\Program Files\Docker\Docker\resources\bin\docker.exe'
Get-Service -Name com.docker.service -ErrorAction SilentlyContinue
```

如果三者都为空，说明不是 PATH 刷新问题，而是系统没有可用 Docker Desktop / Docker CLI。

如果只想先验证 Compose 文件语法，不需要 Docker daemon，可以使用 portable Docker CLI：

```powershell
$env:PATH = (Resolve-Path .\.tools\docker-bin).Path + ';' + $env:PATH
docker --config "$env:USERPROFILE\.docker" compose `
  -f .\contest\pilotdeck-readykit\docker-compose.readykit.yml `
  --env-file .\contest\pilotdeck-readykit\templates\.env.example `
  config
```

真正启动容器仍建议安装 Docker Desktop，因为 `docker compose up` 需要 Docker daemon。

## API Key 还是占位符

现象：

```text
PILOTDECK_API_KEY still uses the placeholder value
```

处理：编辑 `contest/pilotdeck-readykit/.env.local`，替换：

```text
PILOTDECK_API_KEY=replace-with-your-api-key
```

## 端口 3001 被占用

处理：修改 `.env.local`：

```text
SERVER_PORT=3002
```

然后重新启动。

## 国内网络拉取依赖慢

处理方案：

1. 给 Docker Desktop 配置镜像源。
2. 给 `.env.local` 添加代理：

```text
PILOTDECK_PROXY=http://host.docker.internal:7890
```

3. 重新构建：

```powershell
.\contest\pilotdeck-readykit\scripts\start-pilotdeck-docker.ps1 -Rebuild
```

如果构建卡在 Debian 依赖安装，或出现：

```text
Failed to fetch http://deb.debian.org/debian
502 Bad Gateway
The repository ... is not signed
```

ReadyKit 已把构建用的 Debian 源做成可配置参数。默认使用国内 HTTP 镜像源，也避开 slim 基础镜像缺少 CA 证书时的 HTTPS 校验问题。你可以在 `.env.local` 中替换为当前网络更稳定的镜像：

```text
PILOTDECK_DEBIAN_MIRROR=http://mirrors.tuna.tsinghua.edu.cn/debian
PILOTDECK_DEBIAN_SECURITY_MIRROR=http://mirrors.tuna.tsinghua.edu.cn/debian-security
```
## pnpm 拦截原生依赖构建脚本

现象：

```text
ERR_PNPM_IGNORED_BUILDS
Ignored build scripts: bcrypt, better-sqlite3, esbuild, node-pty, sharp, sqlite3
```

原因是新版 pnpm 默认要求显式审核依赖安装脚本。ReadyKit 已把仓库原来的 `package.json#pnpm.onlyBuiltDependencies` 迁移到 `pnpm-workspace.yaml#allowBuilds`，这样 Docker 构建可以非交互式运行，同时仍保持明确白名单。
## UI 健康检查失败

执行：

```powershell
docker compose -f .\contest\pilotdeck-readykit\docker-compose.readykit.yml ps
docker compose -f .\contest\pilotdeck-readykit\docker-compose.readykit.yml logs --tail 120 pilotdeck
```

重点看：

- `Starting PilotDeck`
- `Generated config`
- `UI will be available`
- 模型 provider / API URL 是否正确
- 是否出现依赖构建失败

## 配置文件和环境变量冲突

PilotDeck Docker entrypoint 的逻辑是：如果容器内 `/root/.pilotdeck/pilotdeck.yaml` 已存在，就不会再根据环境变量生成配置。

ReadyKit 的独立 Compose 文件默认不挂载宿主机 YAML，所以会优先走 `.env.local` 自动生成配置。如果你改回官方 `docker-compose.yml`，需要注意 `PILOTDECK_CONFIG` 和本地 YAML 是否存在。

如果想清理 ReadyKit 容器并重来：

```powershell
docker compose -f .\contest\pilotdeck-readykit\docker-compose.readykit.yml down
docker volume ls
```

谨慎删除数据卷，因为这会移除容器内持久化项目数据。
## 本地模型服务不可达

现象：`.env.local` 已切到 Ollama / vLLM / llama.cpp，但 PilotDeck 仍无法调用模型。

先在宿主机验证 OpenAI 兼容接口：

```powershell
Invoke-WebRequest -UseBasicParsing http://localhost:11434/v1/models
Invoke-WebRequest -UseBasicParsing http://localhost:8000/v1/models
```

再从容器内验证。容器访问宿主机不能使用 `localhost`，必须使用 `host.docker.internal`：

```powershell
docker exec pilotdeck-readykit-pilotdeck-1 sh -lc "curl -sS --max-time 20 http://host.docker.internal:11434/v1/models"
```

如果 `.env.local` 改了但容器内 `pilotdeck.yaml` 仍是旧 provider，原因是 Docker entrypoint 只在首次启动时生成配置。删除生成文件后重启：

```powershell
docker exec pilotdeck-readykit-pilotdeck-1 sh -lc 'rm -f /root/.pilotdeck/pilotdeck.yaml'
.\contest\pilotdeck-readykit\scripts\start-pilotdeck-docker.ps1
```

Ollama 不校验 API Key，但 PilotDeck 配置要求非空字符串，所以可写 `PILOTDECK_API_KEY=ollama`。vLLM 通常可写 `PILOTDECK_API_KEY=EMPTY`。
