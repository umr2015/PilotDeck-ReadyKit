param(
  [string]$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..")).Path,
  [string]$EnvFile = (Join-Path (Resolve-Path (Join-Path $PSScriptRoot "..")).Path ".env.local"),
  [string]$ComposeFile = (Join-Path (Resolve-Path (Join-Path $PSScriptRoot "..")).Path "docker-compose.readykit.yml"),
  [switch]$Rebuild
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

function Export-Env {
  param([hashtable]$Values)
  foreach ($key in $Values.Keys) {
    [Environment]::SetEnvironmentVariable($key, [string]$Values[$key], "Process")
  }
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

  throw "Docker was not found. Install Docker Desktop, or provide a portable docker.exe plus compose plugin, then rerun this script."
}

$dockerCommand = Resolve-DockerCommand
& $dockerCommand.Exe @($dockerCommand.BaseArgs + @("info")) | Out-Null

$templateEnv = Join-Path (Resolve-Path (Join-Path $PSScriptRoot "..")).Path "templates\.env.example"
if (-not (Test-Path -LiteralPath $EnvFile)) {
  Copy-Item -LiteralPath $templateEnv -Destination $EnvFile
  Write-Step "Created $EnvFile from templates\.env.example."
  Write-Step "Edit PILOTDECK_API_KEY in .env.local, then rerun this script."
  exit 1
}

$envValues = Read-EnvFile -Path $EnvFile
if ($envValues.ContainsKey("PILOTDECK_API_KEY") -and $envValues["PILOTDECK_API_KEY"] -eq "replace-with-your-api-key") {
  Write-Step "PILOTDECK_API_KEY still uses the placeholder value in $EnvFile."
  Write-Step "Fill it with your provider API key, then rerun this script."
  exit 1
}

$pilotHome = Join-Path $env:USERPROFILE ".pilotdeck"
New-Item -ItemType Directory -Force -Path $pilotHome | Out-Null
$envValues["PILOT_HOME"] = "/root/.pilotdeck"
if ($envValues.ContainsKey("SERVER_PORT")) {
  $env:SERVER_PORT = $envValues["SERVER_PORT"]
}

Export-Env -Values $envValues

Write-Step "Using project root: $ProjectRoot"
Write-Step "Using env file: $EnvFile"
Write-Step "Using compose file: $ComposeFile"
Write-Step "Starting Docker Compose..."

Push-Location $ProjectRoot
try {
  $composeArgs = @("compose", "-f", $ComposeFile, "--env-file", $EnvFile, "up", "-d")
  if ($Rebuild) {
    $composeArgs += "--build"
  }
  & $dockerCommand.Exe @($dockerCommand.BaseArgs + $composeArgs)
}
finally {
  Pop-Location
}

$port = if ($envValues.ContainsKey("SERVER_PORT")) { $envValues["SERVER_PORT"] } else { "3001" }
Write-Step "PilotDeck should be available at http://localhost:$port"
Write-Step "Run scripts\verify-pilotdeck.ps1 to check health and logs."
