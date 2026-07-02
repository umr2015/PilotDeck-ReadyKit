# PilotDeck ReadyKit 参赛说明

## 作品标题

PilotDeck ReadyKit：把 Windows 用户从 0 带到可验证运行的 Docker 部署包

## 作品定位

这是一个面向 PilotDeck 生态共创挑战赛的 Windows + Docker 部署包。它把 Windows 用户常见的 Docker Desktop、WSL2、模型 Provider、端口健康检查、本地模型接入、代理和重启恢复问题整理成一套可执行、可验证、可复现的 ReadyKit。

## 推荐阅读顺序

1. `README.md`
2. `docs/windows-docker-guide.md`
3. `docs/troubleshooting.md`
4. `docs/local-models.md`
5. `docs/validation-record-2026-06-29.md`

## 快速验证

在 PilotDeck 仓库根目录执行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\contest\pilotdeck-readykit\scripts\start-pilotdeck-docker.ps1
.\contest\pilotdeck-readykit\scripts\verify-pilotdeck.ps1
```

或在本包作为独立目录阅读时，参考 `README.md` 将文件放回 PilotDeck 仓库的 `contest/pilotdeck-readykit` 目录。

## 安全说明

本发布包不包含 `.env.local`、真实 API Key、个人联系方式或收货信息。运行时请复制 `templates/.env.example` 并在本地填写自己的模型服务凭据。

