param(
    [ValidateRange(30, 900)]
    [int]$WaitTimeoutSeconds = 240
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

    if (-not (Test-Path -LiteralPath ".env" -PathType Leaf)) {
        throw "Arquivo .env ausente. Copie .env.example para .env antes de iniciar."
    }

    docker compose config --quiet
    if ($LASTEXITCODE -ne 0) {
        throw "docker compose config falhou."
    }

    docker compose build
    if ($LASTEXITCODE -ne 0) {
        throw "O build das imagens falhou."
    }

    docker compose up --detach --wait --wait-timeout $WaitTimeoutSeconds
    if ($LASTEXITCODE -ne 0) {
        throw "O ambiente não ficou saudável no tempo esperado."
    }

    docker compose ps

    Write-Host ""
    Write-Host "SolidaryTech local está pronto:"
    Write-Host "  NGO:       http://localhost:8081"
    Write-Host "  Donation:  http://localhost:8082"
    Write-Host "  Volunteer: http://localhost:8083"
    Write-Host "  DynamoDB:  http://localhost:8000"
    Write-Host "  LocalStack:http://localhost:4566"
} finally {
    Set-Location -LiteralPath $previousLocation
}
