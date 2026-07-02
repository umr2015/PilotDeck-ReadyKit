# Local Models

ReadyKit can use local model servers as long as they expose an OpenAI-compatible Chat Completions API.

## Network rule

PilotDeck runs inside Docker. From inside the container, `localhost` means the container itself, not the Windows host. Use `host.docker.internal` for host-local model servers.

## Ollama

Start Ollama on Windows and verify it from the host:

```powershell
ollama list
Invoke-WebRequest -UseBasicParsing http://localhost:11434/v1/models
```

Use this in `contest/pilotdeck-readykit/.env.local`:

```text
PILOTDECK_MODEL=ollama/qwen2.5-coder:7b
PILOTDECK_LIGHT_MODEL=ollama/qwen2.5-coder:7b
PILOTDECK_API_URL=http://host.docker.internal:11434/v1
PILOTDECK_API_KEY=ollama
```

Ollama accepts any non-empty bearer token for the OpenAI-compatible endpoint; `ollama` is only a local placeholder.

## vLLM

Run vLLM with an OpenAI-compatible server, then verify `http://localhost:8000/v1/models` from Windows.

Example `.env.local`:

```text
PILOTDECK_MODEL=local/<served-model-name>
PILOTDECK_LIGHT_MODEL=local/<served-model-name>
PILOTDECK_API_URL=http://host.docker.internal:8000/v1
PILOTDECK_API_KEY=EMPTY
```

Use the exact model id returned by `/v1/models` after `local/`. If vLLM is launched with `--served-model-name minicpm-local`, use `PILOTDECK_MODEL=local/minicpm-local`.

## llama.cpp / MiniCPM GGUF

MiniCPM GGUF models can be exposed through `llama-server` if the local build supports the model and the OpenAI-compatible endpoints. Start the server on a host port such as `8000`, verify `/v1/models`, then use the same pattern as vLLM:

```text
PILOTDECK_MODEL=local/<model-id-from-v1-models>
PILOTDECK_LIGHT_MODEL=local/<model-id-from-v1-models>
PILOTDECK_API_URL=http://host.docker.internal:8000/v1
PILOTDECK_API_KEY=EMPTY
```

## Regenerating PilotDeck config

The Docker entrypoint generates `/root/.pilotdeck/pilotdeck.yaml` only if it does not already exist. After changing `.env.local`, remove only the generated config and restart:

```powershell
docker exec pilotdeck-readykit-pilotdeck-1 sh -lc 'rm -f /root/.pilotdeck/pilotdeck.yaml'
.\contest\pilotdeck-readykit\scripts\start-pilotdeck-docker.ps1
```

This keeps the Docker volume and project data, unlike `docker compose down -v`.

## Verification

From Windows:

```powershell
Invoke-WebRequest -UseBasicParsing http://localhost:11434/v1/models
```

From the PilotDeck container:

```powershell
docker exec pilotdeck-readykit-pilotdeck-1 sh -lc "curl -sS --max-time 20 http://host.docker.internal:11434/v1/models"
```

Run the ReadyKit health check:

```powershell
.\contest\pilotdeck-readykit\scripts\verify-pilotdeck.ps1
```