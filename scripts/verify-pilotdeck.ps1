param(
  [string]$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..")).Path,
  [string]$ComposeFile = (Join-Path (Resolve-Path (Join-Path $PSScriptRoot "..")).Path "docker-compose.readykit.yml"),
  [string]$EnvFile = (Join-Path (Resolve-Path (Join-Path $PSScriptRoot "..")).Path ".env.local"),
  [int]$Port = 3001,
  [int]$TimeoutSeconds = 60
)

$ErrorActionPreference = "Stop"

function Write-Step {
  param([string]$Message)
  Write-Host "[pilotdeck-readykit] $Message"
}

function Read-EnvFile {
  param([string]$Path)
  $result = @{}
  if (-not (Test-Path -LiteralPath $Path)) {
    return $result
  }
  Get-Content -LiteralPath $Path | ForEach-Object {
    $line = $_.Trim()
    if ($line.Length -gt 0 -and -not $line.StartsWith("#")) {
      $parts = $line.Split("=", 2)
      if ($parts.Count -eq 2) {
        $result[$parts[0].Trim()] = $parts[1].Trim()
      }
    }
  }
  return $result
}

function Resolve-DockerCommand {
  $systemDocker = Get-Command docker -ErrorAction SilentlyContinue
  if ($systemDocker) {
    return [pscustomobject]@{ Exe = "docker"; BaseArgs = @() }
  }

  $portableDocker = Join-Path $ProjectRoot ".tools\docker-cli-nupkg\bin\docker.exe"
  $portableCompose = Join-Path $env:USERPROFILE ".docker\cli-plugins\docker-compose.exe"
  if ((Test-Path -LiteralPath $portableDocker) -and (Test-Path -LiteralPath $portableCompose)) {
    return [pscustomobject]@{
      Exe = $portableDocker
      BaseArgs = @("--config", (Join-Path $env:USERPROFILE ".docker"))
    }
  }

  throw "Docker was not found. Install Docker Desktop, or provide a portable docker.exe plus compose plugin."
}

$dockerCommand = Resolve-DockerCommand
$envValues = Read-EnvFile -Path $EnvFile
if ($envValues.ContainsKey("SERVER_PORT")) {
  $Port = [int]$envValues["SERVER_PORT"]
}

Push-Location $ProjectRoot
try {
  Write-Step "Docker Compose services:"
  & $dockerCommand.Exe @($dockerCommand.BaseArgs + @("compose", "-f", $ComposeFile, "ps"))

  $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
  $healthUrl = "http://localhost:$Port/health"
  $ok = $false
  while ((Get-Date) -lt $deadline) {
    try {
      $response = Invoke-WebRequest -Uri $healthUrl -UseBasicParsing -TimeoutSec 5
      if ($response.StatusCode -eq 200) {
        $ok = $true
        Write-Step "Health check passed: $healthUrl"
        Write-Host $response.Content
        break
      }
    }
    catch {
      Start-Sleep -Seconds 3
    }
  }

  if (-not $ok) {
    Write-Step "Health check did not pass within $TimeoutSeconds seconds."
    Write-Step "Recent container logs:"
    & $dockerCommand.Exe @($dockerCommand.BaseArgs + @("compose", "-f", $ComposeFile, "logs", "--tail", "120", "pilotdeck"))
    exit 1
  }

  if ($envValues.ContainsKey("PILOTDECK_API_URL")) {
    $providerUrl = [string]$envValues["PILOTDECK_API_URL"]
    if ($providerUrl -match "^http://host\.docker\.internal:(\d+)(/.*)?$") {
      $modelsUrl = $providerUrl.TrimEnd("/") + "/models"
      Write-Step "Provider URL from env: $providerUrl"
      Write-Step "Checking provider from inside container: $modelsUrl"
      & $dockerCommand.Exe @($dockerCommand.BaseArgs + @("exec", "pilotdeck-readykit-pilotdeck-1", "sh", "-lc", "curl -sS --max-time 20 '$modelsUrl'"))
    }
  }

  Write-Step "Recent container logs:"
  & $dockerCommand.Exe @($dockerCommand.BaseArgs + @("compose", "-f", $ComposeFile, "logs", "--tail", "40", "pilotdeck"))
}
finally {
  Pop-Location
}
