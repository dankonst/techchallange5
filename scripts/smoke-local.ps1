param(
    [string]$QueueName = "solidarytech-donations-local"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$evidenceDirectory = Join-Path $projectRoot "docs\evidence\02-docker"
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$reportPath = Join-Path $evidenceDirectory "smoke-test-$timestamp.txt"
$runId = "$timestamp-$([Guid]::NewGuid().ToString('N').Substring(0, 8))"
$report = [System.Collections.Generic.List[string]]::new()
$failed = $false
$ngoPassed = $false
$donationPassed = $false
$volunteerPassed = $false
$previousLocation = Get-Location

function Add-Result {
    param(
        [string]$Service,
        [string]$Check,
        [string]$Status,
        [string]$Details
    )

    $line = "[$Status] $Service | $Check | $Details"
    $script:report.Add($line)
    Write-Host $line
}

function Assert-True {
    param(
        [bool]$Condition,
        [string]$Message
    )

    if (-not $Condition) {
        throw $Message
    }
}

try {
    Set-Location -LiteralPath $projectRoot
    [IO.Directory]::CreateDirectory($evidenceDirectory) | Out-Null

    $report.Add("SolidaryTech local smoke test")
    $report.Add("Timestamp: $((Get-Date).ToString('o'))")
    $report.Add("Run ID: $runId")
    $report.Add("")

    docker compose ps --status running *> $null
    if ($LASTEXITCODE -ne 0) {
        throw "O ambiente Docker Compose não está em execução."
    }

    try {
        $health = Invoke-RestMethod -Method Get -Uri "http://localhost:8081/health" -TimeoutSec 10
        Assert-True ($health.status -eq "ok") "Health do NGO retornou status inesperado."
        Add-Result "NGO" "GET /health" "PASS" "status=ok"

        $ngoEmail = "ngo-$runId@example.local"
        $ngoBody = @{
            name = "ONG Smoke $runId"
            email = $ngoEmail
            cause = "Teste local"
            city = "São Paulo"
        } | ConvertTo-Json -Compress
        $ngo = Invoke-RestMethod -Method Post -Uri "http://localhost:8081/ngos" `
            -ContentType "application/json" -Body $ngoBody -TimeoutSec 10
        Assert-True ($ngo.email -eq $ngoEmail) "POST de NGO não devolveu o e-mail criado."
        Add-Result "NGO" "POST /ngos" "PASS" "email=$ngoEmail"

        $ngos = @(Invoke-RestMethod -Method Get -Uri "http://localhost:8081/ngos" -TimeoutSec 10)
        Assert-True (@($ngos | Where-Object { $_.email -eq $ngoEmail }).Count -ge 1) `
            "GET de ONGs não encontrou o registro criado."
        Add-Result "NGO" "GET /ngos" "PASS" "registro persistido"
        $ngoPassed = $true
    } catch {
        Add-Result "NGO" "fluxo" "FAIL" $_.Exception.Message
        $failed = $true
    }

    try {
        $health = Invoke-RestMethod -Method Get -Uri "http://localhost:8082/health" -TimeoutSec 10
        Assert-True ($health.status -eq "ok") "Health de Donation retornou status inesperado."
        Add-Result "Donation" "GET /health" "PASS" "status=ok"

        $donorName = "Doador Smoke $runId"
        $donationBody = @{
            ngo_id = 1
            amount = 25.50
            donor_name = $donorName
        } | ConvertTo-Json -Compress
        $donation = Invoke-RestMethod -Method Post -Uri "http://localhost:8082/donations" `
            -ContentType "application/json" -Body $donationBody -TimeoutSec 10
        Assert-True ($donation.donor_name -eq $donorName) `
            "POST de Donation não devolveu o doador criado."
        Add-Result "Donation" "POST /donations" "PASS" "id=$($donation.id)"

        $donations = @(Invoke-RestMethod -Method Get -Uri "http://localhost:8082/donations" -TimeoutSec 10)
        Assert-True (@($donations | Where-Object { $_.donor_name -eq $donorName }).Count -ge 1) `
            "GET de Donations não encontrou o registro criado."
        Add-Result "Donation" "GET /donations" "PASS" "registro persistido"

        $queueUrl = (& docker compose exec -T localstack awslocal sqs get-queue-url `
            --queue-name $QueueName --query QueueUrl --output text).Trim()
        if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($queueUrl)) {
            throw "Não foi possível obter a URL da fila SQS local."
        }

        $messageFound = $false
        for ($attempt = 1; $attempt -le 10 -and -not $messageFound; $attempt++) {
            $messageJson = & docker compose exec -T localstack awslocal sqs receive-message `
                --queue-url $queueUrl --max-number-of-messages 10 --wait-time-seconds 2 `
                --visibility-timeout 1 --output json
            if ($LASTEXITCODE -ne 0) {
                throw "Falha ao consultar mensagens da fila SQS local."
            }
            if (-not [string]::IsNullOrWhiteSpace(($messageJson -join ""))) {
                $messageResponse = ($messageJson -join [Environment]::NewLine) | ConvertFrom-Json
                foreach ($message in @($messageResponse.Messages)) {
                    if ($null -ne $message -and $message.Body -like "*$donorName*") {
                        $messageFound = $true
                        break
                    }
                }
            }
            if (-not $messageFound) {
                Start-Sleep -Seconds 1
            }
        }
        Assert-True $messageFound "Evento da doação não foi encontrado na fila SQS local."
        Add-Result "Donation" "SQS publish" "PASS" "evento confirmado"
        $donationPassed = $true
    } catch {
        Add-Result "Donation" "fluxo" "FAIL" $_.Exception.Message
        $failed = $true
    }

    try {
        $health = Invoke-RestMethod -Method Get -Uri "http://localhost:8083/health" -TimeoutSec 10
        Assert-True ($health.status -eq "ok") "Health de Volunteer retornou status inesperado."
        Add-Result "Volunteer" "GET /health" "PASS" "status=ok"

        $volunteerEmail = "volunteer-$runId@example.local"
        $volunteerBody = @{
            name = "Volunteer Smoke $runId"
            email = $volunteerEmail
            ngo_id = 1
        } | ConvertTo-Json -Compress
        $volunteer = Invoke-RestMethod -Method Post -Uri "http://localhost:8083/volunteers" `
            -ContentType "application/json" -Body $volunteerBody -TimeoutSec 10
        Assert-True ($volunteer.email -eq $volunteerEmail) `
            "POST de Volunteer não devolveu o voluntário criado."
        Add-Result "Volunteer" "POST /volunteers" "PASS" "email=$volunteerEmail"

        $volunteers = @(Invoke-RestMethod -Method Get `
            -Uri "http://localhost:8083/volunteers/1" -TimeoutSec 10)
        Assert-True (@($volunteers | Where-Object { $_.email -eq $volunteerEmail }).Count -ge 1) `
            "GET de Volunteers não encontrou o registro criado."
        Add-Result "Volunteer" "GET /volunteers/<ngo_id>" "PASS" "registro persistido"
        $volunteerPassed = $true
    } catch {
        Add-Result "Volunteer" "fluxo" "FAIL" $_.Exception.Message
        $failed = $true
    }

    $report.Add("")
    $report.Add("Resumo:")
    $report.Add("NGO=$($(if ($ngoPassed) { 'PASS' } else { 'FAIL' }))")
    $report.Add("Donation=$($(if ($donationPassed) { 'PASS' } else { 'FAIL' }))")
    $report.Add("Volunteer=$($(if ($volunteerPassed) { 'PASS' } else { 'FAIL' }))")
} catch {
    Add-Result "Ambiente" "smoke test" "FAIL" $_.Exception.Message
    $failed = $true
} finally {
    [IO.File]::WriteAllLines(
        $reportPath,
        $report,
        (New-Object Text.UTF8Encoding($false))
    )
    Set-Location -LiteralPath $previousLocation
}

Write-Host "Relatório: $reportPath"

if ($failed) {
    exit 1
}
