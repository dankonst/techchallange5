[CmdletBinding()]
param(
    [string] $ClusterName = 'solidarytech-development-eks',
    [string] $Namespace = 'solidarytech',
    [string] $AwsRegion = 'us-east-1'
)

$ErrorActionPreference = 'Stop'

function Assert-Command {
    param([Parameter(Mandatory)][string] $Name)

    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Comando obrigatório não encontrado: $Name"
    }
}

function Assert-EnvironmentVariable {
    param([Parameter(Mandatory)][string] $Name)

    $value = [Environment]::GetEnvironmentVariable($Name, 'Process')
    if ([string]::IsNullOrWhiteSpace($value)) {
        throw "Variável de ambiente obrigatória ausente: $Name"
    }
}

function ConvertTo-SecretData {
    param([Parameter(Mandatory)][hashtable] $Values)

    $encoded = [ordered]@{}
    foreach ($entry in $Values.GetEnumerator()) {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes([string]$entry.Value)
        $encoded[$entry.Key] = [System.Convert]::ToBase64String($bytes)
    }
    return $encoded
}

function Apply-KubernetesSecret {
    param(
        [Parameter(Mandatory)][string] $Name,
        [Parameter(Mandatory)][hashtable] $Values
    )

    $manifest = [ordered]@{
        apiVersion = 'v1'
        kind       = 'Secret'
        metadata   = [ordered]@{
            name        = $Name
            namespace   = $Namespace
            labels      = [ordered]@{
                'app.kubernetes.io/part-of'    = 'solidarytech'
                'app.kubernetes.io/managed-by' = 'runtime-bootstrap'
            }
            annotations = [ordered]@{
                'solidarytech.io/credential-mode' = 'aws-academy-temporary'
            }
        }
        type       = 'Opaque'
        data       = ConvertTo-SecretData -Values $Values
    }

    $manifest |
        ConvertTo-Json -Depth 8 -Compress |
        kubectl apply -f -
    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao aplicar o Secret $Name."
    }
}

function Get-DatabaseConnection {
    param([Parameter(Mandatory)][ValidateSet('ngo', 'donation')][string] $Domain)

    $identifier = "solidarytech-development-$Domain"
    $database = aws rds describe-db-instances `
        --region $AwsRegion `
        --db-instance-identifier $identifier `
        --query 'DBInstances[0].{Host:Endpoint.Address,Port:Endpoint.Port,Database:DBName,SecretArn:MasterUserSecret.SecretArn}' `
        --output json |
        ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao consultar o RDS $identifier."
    }

    $credentials = aws secretsmanager get-secret-value `
        --region $AwsRegion `
        --secret-id $database.SecretArn `
        --query SecretString `
        --output text |
        ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao ler o secret gerenciado do RDS $identifier."
    }

    $username = [System.Uri]::EscapeDataString([string]$credentials.username)
    $password = [System.Uri]::EscapeDataString([string]$credentials.password)
    $hostName = [string]$database.Host
    $port = [int]$database.Port
    $databaseName = [string]$database.Database

    if (
        [string]::IsNullOrWhiteSpace($username) -or
        [string]::IsNullOrWhiteSpace($password) -or
        [string]::IsNullOrWhiteSpace($hostName) -or
        [string]::IsNullOrWhiteSpace($databaseName)
    ) {
        throw "Dados incompletos retornados para o RDS $identifier."
    }

    return "postgresql://${username}:${password}@${hostName}:${port}/${databaseName}?sslmode=require"
}

Assert-Command -Name aws
Assert-Command -Name kubectl
Assert-EnvironmentVariable -Name AWS_ACCESS_KEY_ID
Assert-EnvironmentVariable -Name AWS_SECRET_ACCESS_KEY
Assert-EnvironmentVariable -Name AWS_SESSION_TOKEN

if ([string]::IsNullOrWhiteSpace($env:KUBECONFIG) -or -not (Test-Path -LiteralPath $env:KUBECONFIG)) {
    throw 'KUBECONFIG dedicado do EKS não foi informado ou não existe.'
}

$currentContext = [string](kubectl config current-context)
if ($LASTEXITCODE -ne 0 -or $currentContext -notmatch [regex]::Escape($ClusterName)) {
    throw "O contexto atual do KUBECONFIG não corresponde ao cluster $ClusterName."
}

$identity = aws sts get-caller-identity --output json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) {
    throw 'Credenciais AWS temporárias inválidas.'
}

$clusterArn = [string](aws eks describe-cluster `
    --region $AwsRegion `
    --name $ClusterName `
    --query cluster.arn `
    --output text)
if ($LASTEXITCODE -ne 0 -or ($clusterArn -split ':')[4] -ne [string]$identity.Account) {
    throw 'A sessão AWS não corresponde à conta do cluster EKS.'
}

@{
    apiVersion = 'v1'
    kind       = 'Namespace'
    metadata   = @{ name = $Namespace }
} |
    ConvertTo-Json -Depth 4 -Compress |
    kubectl apply -f -
if ($LASTEXITCODE -ne 0) {
    throw "Falha ao preparar o namespace $Namespace."
}

$ngoDatabaseUrl = Get-DatabaseConnection -Domain ngo
$donationDatabaseUrl = Get-DatabaseConnection -Domain donation
$sqsQueueUrl = [string](aws sqs get-queue-url `
    --region $AwsRegion `
    --queue-name solidarytech-development-donations `
    --query QueueUrl `
    --output text)
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($sqsQueueUrl)) {
    throw 'Falha ao consultar a fila SQS de doações.'
}

Apply-KubernetesSecret -Name 'ngo-service-secret' -Values @{
    DATABASE_URL = $ngoDatabaseUrl
}
Apply-KubernetesSecret -Name 'donation-service-secret' -Values @{
    DATABASE_URL          = $donationDatabaseUrl
    AWS_ACCESS_KEY_ID     = $env:AWS_ACCESS_KEY_ID
    AWS_SECRET_ACCESS_KEY = $env:AWS_SECRET_ACCESS_KEY
    AWS_SESSION_TOKEN     = $env:AWS_SESSION_TOKEN
    AWS_SQS_URL           = $sqsQueueUrl
}
Apply-KubernetesSecret -Name 'volunteer-service-secret' -Values @{
    AWS_ACCESS_KEY_ID     = $env:AWS_ACCESS_KEY_ID
    AWS_SECRET_ACCESS_KEY = $env:AWS_SECRET_ACCESS_KEY
    AWS_SESSION_TOKEN     = $env:AWS_SESSION_TOKEN
}

Write-Host 'Bootstrap concluído: 3 Secrets aplicados (valores omitidos).'
Write-Host 'Modo: credenciais temporárias exclusivas do AWS Academy.'
