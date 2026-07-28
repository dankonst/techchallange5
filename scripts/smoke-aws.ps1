[CmdletBinding()]
param(
    [string] $ClusterName = 'solidarytech-development-eks',
    [string] $Namespace = 'solidarytech',
    [string] $AwsRegion = 'us-east-1'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$projectRoot = Split-Path -Parent $PSScriptRoot
$evidenceDirectory = Join-Path $projectRoot 'docs\evidence\09-aws-deployment'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$reportPath = Join-Path $evidenceDirectory "smoke-test-$timestamp.txt"
$report = [System.Collections.Generic.List[string]]::new()

if ([string]::IsNullOrWhiteSpace($env:KUBECONFIG) -or -not (Test-Path -LiteralPath $env:KUBECONFIG)) {
    throw 'KUBECONFIG dedicado do EKS não foi informado ou não existe.'
}

$currentContext = [string](kubectl config current-context)
if ($LASTEXITCODE -ne 0 -or $currentContext -notmatch [regex]::Escape($ClusterName)) {
    throw "O contexto atual não corresponde ao cluster $ClusterName."
}

$pythonScript = @'
import json
import urllib.request
import uuid

run_id = uuid.uuid4().hex[:12]

def call(method, url, body=None):
    payload = None if body is None else json.dumps(body).encode("utf-8")
    request = urllib.request.Request(
        url,
        data=payload,
        method=method,
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(request, timeout=20) as response:
        return json.loads(response.read().decode("utf-8"))

ngo_health = call("GET", "http://ngo-service:8081/health")
ngo_email = f"ngo-aws-{run_id}@example.invalid"
ngo = call("POST", "http://ngo-service:8081/ngos", {
    "name": f"ONG AWS {run_id}",
    "email": ngo_email,
    "cause": "Smoke test AWS",
    "city": "Sao Paulo",
})
ngos = call("GET", "http://ngo-service:8081/ngos")

donation_health = call("GET", "http://donation-service:8082/health")
donor_name = f"Donor AWS {run_id}"
donation = call("POST", "http://donation-service:8082/donations", {
    "ngo_id": ngo["id"],
    "amount": 25.50,
    "donor_name": donor_name,
})
donations = call("GET", "http://donation-service:8082/donations")

volunteer_health = call("GET", "http://volunteer-service:8083/health")
volunteer_email = f"volunteer-aws-{run_id}@example.invalid"
volunteer = call("POST", "http://volunteer-service:8083/volunteers", {
    "name": f"Volunteer AWS {run_id}",
    "email": volunteer_email,
    "ngo_id": ngo["id"],
})
volunteers = call("GET", f"http://volunteer-service:8083/volunteers/{ngo['id']}")

print(json.dumps({
    "run_id": run_id,
    "ngo_health": ngo_health.get("status") == "ok",
    "ngo_email": ngo_email,
    "ngo_id": ngo["id"],
    "ngo_persisted": any(item.get("email") == ngo_email for item in ngos),
    "donation_health": donation_health.get("status") == "ok",
    "donor_name": donor_name,
    "donation_id": donation["id"],
    "donation_persisted": any(item.get("donor_name") == donor_name for item in donations),
    "volunteer_health": volunteer_health.get("status") == "ok",
    "volunteer_email": volunteer_email,
    "volunteer_persisted": any(item.get("email") == volunteer_email for item in volunteers),
}, separators=(",", ":")))
'@

$smokeOutput = $pythonScript |
    kubectl exec -i -n $Namespace deployment/ngo-service -- python -
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao executar o fluxo HTTP dentro do cluster.'
}
$result = ($smokeOutput -join [Environment]::NewLine) | ConvertFrom-Json

$httpChecks = [ordered]@{
    'NGO health'             = [bool]$result.ngo_health
    'NGO PostgreSQL'         = [bool]$result.ngo_persisted
    'Donation health'        = [bool]$result.donation_health
    'Donation PostgreSQL'    = [bool]$result.donation_persisted
    'Volunteer health'       = [bool]$result.volunteer_health
    'Volunteer DynamoDB API' = [bool]$result.volunteer_persisted
}
foreach ($check in $httpChecks.GetEnumerator()) {
    if (-not $check.Value) {
        throw "Falha no check: $($check.Key)"
    }
}

$queueUrl = [string](aws sqs get-queue-url `
    --region $AwsRegion `
    --queue-name solidarytech-development-donations `
    --query QueueUrl `
    --output text)
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($queueUrl)) {
    throw 'Falha ao localizar a fila SQS.'
}

$sqsMessageFound = $false
for ($attempt = 1; $attempt -le 10 -and -not $sqsMessageFound; $attempt++) {
    $messages = aws sqs receive-message `
        --region $AwsRegion `
        --queue-url $queueUrl `
        --max-number-of-messages 10 `
        --wait-time-seconds 2 `
        --visibility-timeout 1 `
        --output json |
        ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) {
        throw 'Falha ao consultar mensagens na SQS.'
    }

    foreach ($message in @($messages.Messages)) {
        if ($null -ne $message -and [string]$message.Body -like "*$($result.donor_name)*") {
            $sqsMessageFound = $true
            break
        }
    }
}
if (-not $sqsMessageFound) {
    throw 'Evento da doação não foi confirmado na SQS.'
}

$dynamoItems = aws dynamodb scan `
    --region $AwsRegion `
    --table-name solidarytech-development-volunteers `
    --projection-expression 'email' `
    --output json |
    ConvertFrom-Json
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao consultar a tabela DynamoDB.'
}
$dynamoRecordFound = @(
    $dynamoItems.Items |
        Where-Object { $_.email.S -eq [string]$result.volunteer_email }
).Count -ge 1
if (-not $dynamoRecordFound) {
    throw 'Registro do voluntário não foi confirmado diretamente no DynamoDB.'
}

$application = kubectl get application solidarytech-aws -n argocd -o json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao consultar a Application do ArgoCD.'
}
$argocdPassed = (
    $application.status.sync.status -eq 'Synced' -and
    $application.status.health.status -eq 'Healthy' -and
    $application.status.operationState.phase -eq 'Succeeded'
)
if (-not $argocdPassed) {
    throw 'ArgoCD não está Synced, Healthy e Succeeded.'
}

$nodes = kubectl get nodes -o json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao consultar os nodes EKS.'
}
$readyNodes = @(
    $nodes.items |
        Where-Object {
            @($_.status.conditions | Where-Object {
                $_.type -eq 'Ready' -and $_.status -eq 'True'
            }).Count -ge 1
        }
)
if ($readyNodes.Count -ne 2) {
    throw "Quantidade inesperada de nodes Ready: $($readyNodes.Count)"
}

$report.Add('SolidaryTech AWS runtime smoke test')
$report.Add("Timestamp: $((Get-Date).ToUniversalTime().ToString('o'))")
$report.Add("Run ID: $($result.run_id)")
$report.Add('Account ID, endpoints, IPs e credenciais: omitted')
$report.Add('')
foreach ($check in $httpChecks.GetEnumerator()) {
    $report.Add("[PASS] $($check.Key)")
}
$report.Add('[PASS] Donation SQS event')
$report.Add('[PASS] Volunteer DynamoDB direct read')
$report.Add('[PASS] ArgoCD Synced / Healthy / Succeeded')
$report.Add('[PASS] EKS nodes Ready = 2')
$report.Add('')
$report.Add('Summary: PASS')

[System.IO.Directory]::CreateDirectory($evidenceDirectory) | Out-Null
[System.IO.File]::WriteAllLines(
    $reportPath,
    $report,
    (New-Object System.Text.UTF8Encoding($false))
)

$report | ForEach-Object { Write-Host $_ }
Write-Host "Evidence: $reportPath"
