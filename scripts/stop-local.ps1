param(
    [switch]$Volumes
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$previousLocation = Get-Location

try {
    Set-Location -LiteralPath $projectRoot

    $ErrorActionPreference = "Continue"
    docker info *> $null
    $dockerInfoExitCode = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    if ($dockerInfoExitCode -ne 0) {
        throw "Docker não está disponível ou o daemon não está ativo."
    }

    if ($Volumes) {
        Write-Warning "Remoção explícita de volumes solicitada."
        docker compose down --volumes
    } else {
        docker compose down
        Write-Host "Volumes preservados. Use -Volumes somente para um reset explícito."
    }

    if ($LASTEXITCODE -ne 0) {
        throw "docker compose down falhou."
    }
} finally {
    Set-Location -LiteralPath $previousLocation
}
