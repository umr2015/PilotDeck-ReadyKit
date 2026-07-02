# PilotDeck ReadyKit 参赛作战计划

> 目标：把 ReadyKit 从“能跑的部署包”包装成“可复现、可传播、能体现 PilotDeck 核心价值的参赛作品”。

## 作品定位

作品标题：

```text
PilotDeck ReadyKit：把 Windows 用户从 0 带到可验证运行的 Docker 部署包
```

推荐赛道：

```text
赛道一：部署赛道 —— 极客部署与生态拓展
```

核心判断：这个作品不应只讲“我把 PilotDeck 跑起来了”，而要讲“我把 Windows 用户最容易失败的路径产品化了”。评审更容易认可的点是可复现、可迁移、能降低新用户上手门槛。

## 差异化卖点

1. **Windows 真实阻塞点闭环**
   - Docker Desktop 安装失败路径。
   - WSL 未启用和重启恢复。
   - Docker 数据迁移到 D 盘。
   - `localhost:3001` 访问问题。
   - WSL localhost 代理警告。

2. **不止启动，还能验收**
   - `docker compose config --quiet` 实测解析。
   - `/health` 健康检查。
   - `verify-pilotdeck.ps1` 自检脚本。
   - 容器内 `pilotdeck.yaml` 脱敏核验。

3. **模型路线有工程判断**
   - 本地 Ollama MiniCPM5-1B 已实测。
   - 明确记录了 MiniCPM5-1B 在当前 PilotDeck tool calling 链路中的限制。
   - 切换到 DeepSeek API 作为稳定 fallback，保证参赛演示可用。

4. **能解释 PilotDeck 的核心价值**
   - WorkSpace 隔离。
   - 白盒记忆。
   - 智能路由。
   - Always-on。
   - OpenAI 兼容 provider / 本地模型接入。

## 最小获奖版本

必须完成：

1. GitHub 仓库或分支里包含 `contest/pilotdeck-readykit`。
2. README 能让 Windows 用户按步骤跑起来。
3. `docker compose config --quiet` 有实测记录。
4. `verify-pilotdeck.ps1` 有截图或录屏。
5. 浏览器打开 `http://localhost:3001` 有截图。
6. PilotDeck 内发送一条消息并返回，有截图或录屏。
7. 作品登记表提交，且作品链接可公开访问。

## 加分版本

建议补齐：

1. 录屏 2-4 分钟，不追求炫技，重点展示失败点被消除。
2. 技术博客一篇，结构按 `submission-copy.md` 写。
3. 截图组合图：
   - ReadyKit 文件目录。
   - Compose config 通过。
   - Health check 通过。
   - PilotDeck UI。
   - DeepSeek 配置脱敏结果。
4. 对比表：官方 macOS/Linux 路径 vs ReadyKit Windows 路径。
5. “本地模型尝试”一节，强调不是绕开本地模型，而是根据 tool calling 约束做稳定取舍。

## 录屏脚本

```text
大家好，这是 PilotDeck ReadyKit，一个面向 Windows 用户的 Docker 部署和验证包。

PilotDeck 官方脚本主要面向 macOS 和 Linux，Windows 用户常见问题不是不会用 Agent，而是卡在 Docker、WSL、Node 原生依赖、模型配置、端口和代理上。

我这个 ReadyKit 做了三件事：
第一，用独立 Docker Compose 和 PowerShell 脚本把启动路径固定下来；
第二，用 docker compose config、/health 和 verify 脚本把“是否真的跑通”变成可验证结果；
第三，把本地模型、DeepSeek、OpenAI 兼容接口、代理和排错路径都文档化。

这里先看 Compose 配置解析，通过。
再看健康检查，localhost:3001/health 返回 ok。
浏览器打开 PilotDeck，发送一条消息，可以正常返回。

我也实测了本地 MiniCPM5-1B，通过 Ollama 能启动，但当前 PilotDeck 的任务链路需要 tool calling，这个模型在 Ollama 下会提示 does not support tools，所以最终演示链路切到 DeepSeek，保证工具调用和稳定性。

这个作品的价值不是单次跑通，而是把 Windows 用户从 0 到可验证运行的过程沉淀成一套可复用 ReadyKit。
```

## 提交清单

报名表：

- 昵称 / 联系方式。
- 参赛赛道：部署赛道。
- 作品方向：Windows + Docker ReadyKit。
- PilotDeck GitHub Star 截图。

作品登记表：

- 作品标题。
- 作品摘要。
- GitHub 链接。
- 技术博客链接。
- 录屏或截图链接。
- 收货信息。

## 发布建议

优先级：

1. GitHub：作为作品主链接，确保目录和 README 清晰。
2. 知乎 / 掘金：写技术博客，承接评审阅读。
3. B 站 / 小红书：短录屏，展示真实跑通。

发布标题建议：

```text
我给 PilotDeck 做了一个 Windows + Docker ReadyKit：从安装到健康检查一次跑通
```

## 风险与处理

1. **API Key 不能公开**
   - 所有截图必须打码。
   - 使用 `docker compose config --quiet`，不要展示完整 `config` 输出。

2. **LFS 媒体缺失**
   - 说明这是官方仓库 LFS 配额问题，不影响 ReadyKit 功能。
   - 不把缺失 assets 作为作品核心。

3. **本地 MiniCPM5-1B tool calling 不支持**
   - 诚实说明已验证。
   - 作为工程取舍亮点：稳定参赛演示用 DeepSeek，本地模型方案作为扩展文档保留。

4. **评审无法复现 D 盘路径**
   - 文档里不要硬编码个人路径作为唯一方案。
   - D 盘路径只放在验收记录里，通用 README 使用相对路径。

## 下一步

1. 把 `contest/pilotdeck-readykit` 推到公开 GitHub 仓库或可访问分支。
2. 录制 2-4 分钟演示视频。
3. 按 `submission-copy.md` 发布技术博客。
4. 填报名表和作品登记表。
5. 登记表提交后，再检查一次作品链接是否无需登录即可访问。

