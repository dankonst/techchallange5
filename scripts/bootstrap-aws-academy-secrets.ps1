[CmdletBinding()]
param(
    [string] $ClusterName = 'solidarytech-development-eks',
    [string] $Namespace = 'solidarytech',
    [string] $TerraformDirectory
)

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($TerraformDirectory)) {
    $TerraformDirectory = Join-Path $projectRoot 'infrastructure\terraform\environments\development'
}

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

function New-SecureTemporaryDirectory {
    $path = Join-Path (
        [System.IO.Path]::GetTempPath()
    ) "solidarytech-secrets-$([System.Guid]::NewGuid().ToString('N'))"
    [System.IO.Directory]::CreateDirectory($path) | Out-Null

    if ($IsWindows -or $env:OS -eq 'Windows_NT') {
        $identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
        $security = New-Object System.Security.AccessControl.DirectorySecurity
        $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            $identity.User,
            [System.Security.AccessControl.FileSystemRights]::FullControl,
            (
                [System.Security.AccessControl.InheritanceFlags]::ContainerInherit -bor
                [System.Security.AccessControl.InheritanceFlags]::ObjectInherit
            ),
            [System.Security.AccessControl.PropagationFlags]::None,
            [System.Security.AccessControl.AccessControlType]::Allow
        )
        $security.SetAccessRuleProtection($true, $false)
        $security.AddAccessRule($rule)
        [System.IO.Directory]::SetAccessControl($path, $security)
    }

    return $path
}

function Write-SecretManifest {
    param(
        [Parameter(Mandatory)][string] $Directory,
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

    $manifestPath = Join-Path $Directory "$Name.json"
    [System.IO.File]::WriteAllText(
        $manifestPath,
        ($manifest | ConvertTo-Json -Depth 8 -Compress),
        (New-Object System.Text.UTF8Encoding($false))
    )
    return $manifestPath
}

function Get-DatabaseConnection {
    param(
        [Parameter(Mandatory)][ValidateSet('ngo', 'donation')][string] $Domain,
        [Parameter(Mandatory)] $TerraformOutputs,
        [Parameter(Mandatory)][string] $AwsRegion
    )

    $secretArn = [string]$TerraformOutputs.rds_secret_arns.value.$Domain
    $credentials = aws secretsmanager get-secret-value `
        --region $AwsRegion `
        --secret-id $secretArn `
        --query SecretString `
        --output text |
        ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao ler o secret gerenciado do RDS $Domain."
    }

    $username = [System.Uri]::EscapeDataString([string]$credentials.username)
    $password = [System.Uri]::EscapeDataString([string]$credentials.password)
    $hostName = [string]$TerraformOutputs.rds_endpoints.value.$Domain
    $port = [int]$TerraformOutputs.rds_ports.value.$Domain
    $databaseName = [string]$TerraformOutputs.rds_database_names.value.$Domain

    if (
        [string]::IsNullOrWhiteSpace($secretArn) -or
        [string]::IsNullOrWhiteSpace($username) -or
        [string]::IsNullOrWhiteSpace($password) -or
        [string]::IsNullOrWhiteSpace($hostName) -or
        [string]::IsNullOrWhiteSpace($databaseName)
    ) {
        throw "Outputs ou credenciais incompletos para o RDS $Domain."
    }

    return "postgresql://${username}:${password}@${hostName}:${port}/${databaseName}?sslmode=require"
}

Assert-Command -Name aws
Assert-Command -Name kubectl
Assert-Command -Name terraform
Assert-EnvironmentVariable -Name AWS_ACCESS_KEY_ID
Assert-EnvironmentVariable -Name AWS_SECRET_ACCESS_KEY
Assert-EnvironmentVariable -Name AWS_SESSION_TOKEN
Assert-EnvironmentVariable -Name AWS_REGION

$awsRegion = [string]$env:AWS_REGION
if ([string]::IsNullOrWhiteSpace($env:KUBECONFIG) -or -not (Test-Path -LiteralPath $env:KUBECONFIG)) {
    throw 'KUBECONFIG dedicado do EKS não foi informado ou não existe.'
}
if (-not (Test-Path -LiteralPath $TerraformDirectory -PathType Container)) {
    throw 'Diretório Terraform development não encontrado.'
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
    --region $awsRegion `
    --name $ClusterName `
    --query cluster.arn `
    --output text)
if ($LASTEXITCODE -ne 0 -or ($clusterArn -split ':')[4] -ne [string]$identity.Account) {
    throw 'A sessão AWS não corresponde à conta do cluster EKS.'
}

$terraformOutputs = terraform "-chdir=$TerraformDirectory" output -json |
    ConvertFrom-Json
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao consultar os outputs do Terraform development.'
}

$requiredOutputs = @(
    'dynamodb_table_name',
    'sqs_queue_url',
    'rds_secret_arns',
    'rds_endpoints',
    'rds_ports',
    'rds_database_names'
)
foreach ($outputName in $requiredOutputs) {
    if ($null -eq $terraformOutputs.$outputName) {
        throw "Output Terraform obrigatório ausente: $outputName"
    }
}

$ngoDatabaseUrl = Get-DatabaseConnection `
    -Domain ngo `
    -TerraformOutputs $terraformOutputs `
    -AwsRegion $awsRegion
$donationDatabaseUrl = Get-DatabaseConnection `
    -Domain donation `
    -TerraformOutputs $terraformOutputs `
    -AwsRegion $awsRegion

# Exceção temporária para AWS Academy. Em produção, utilizar IRSA.
$databaseValues = @{
    NGO_DATABASE_URL      = $ngoDatabaseUrl
    DONATION_DATABASE_URL = $donationDatabaseUrl
}
$runtimeValues = @{
    AWS_ACCESS_KEY_ID     = $env:AWS_ACCESS_KEY_ID
    AWS_SECRET_ACCESS_KEY = $env:AWS_SECRET_ACCESS_KEY
    AWS_SESSION_TOKEN     = $env:AWS_SESSION_TOKEN
    AWS_REGION            = $awsRegion
    AWS_SQS_URL           = [string]$terraformOutputs.sqs_queue_url.value
    AWS_DYNAMODB_TABLE    = [string]$terraformOutputs.dynamodb_table_name.value
}

$temporaryDirectory = $null
try {
    $temporaryDirectory = New-SecureTemporaryDirectory
    $databaseManifest = Write-SecretManifest `
        -Directory $temporaryDirectory `
        -Name 'solidarytech-database-secrets' `
        -Values $databaseValues
    $runtimeManifest = Write-SecretManifest `
        -Directory $temporaryDirectory `
        -Name 'solidarytech-aws-academy-runtime' `
        -Values $runtimeValues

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

    kubectl apply -f $databaseManifest
    if ($LASTEXITCODE -ne 0) {
        throw 'Falha ao aplicar solidarytech-database-secrets.'
    }
    kubectl apply -f $runtimeManifest
    if ($LASTEXITCODE -ne 0) {
        throw 'Falha ao aplicar solidarytech-aws-academy-runtime.'
    }
}
finally {
    $databaseValues.Clear()
    $runtimeValues.Clear()
    if (
        -not [string]::IsNullOrWhiteSpace($temporaryDirectory) -and
        [System.IO.Directory]::Exists($temporaryDirectory)
    ) {
        [System.IO.Directory]::Delete($temporaryDirectory, $true)
    }
}

Write-Host "Namespace: $Namespace"
Write-Host 'Secrets aplicados: solidarytech-database-secrets, solidarytech-aws-academy-runtime'
Write-Host 'Valores sensíveis e arquivos temporários: removidos/omitidos'
Write-Host 'Exceção temporária para AWS Academy. Em produção, utilizar IRSA.'
