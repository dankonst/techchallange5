[CmdletBinding()]
param(
    [string] $ClusterName = 'solidarytech-development-eks',
    [string] $AwsRegion = 'us-east-1',
    [string] $RepositoryUrl = 'https://github.com/dankonst/techchallange5.git',
    [string] $Revision = 'main',
    [string] $ImageTag = 'aws-8988747'
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
    throw 'AWS CLI não encontrado.'
}
if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    throw 'kubectl não encontrado.'
}
if ([string]::IsNullOrWhiteSpace($env:KUBECONFIG) -or -not (Test-Path -LiteralPath $env:KUBECONFIG)) {
    throw 'KUBECONFIG dedicado do EKS não foi informado ou não existe.'
}

$currentContext = [string](kubectl config current-context)
if ($LASTEXITCODE -ne 0 -or $currentContext -notmatch [regex]::Escape($ClusterName)) {
    throw "O contexto atual do KUBECONFIG não corresponde ao cluster $ClusterName."
}

kubectl get customresourcedefinition applications.argoproj.io -o name 1>$null
if ($LASTEXITCODE -ne 0) {
    throw 'A CRD Application do ArgoCD ainda não está instalada.'
}

$repositories = @(
    'solidarytech-ngo-service',
    'solidarytech-donation-service',
    'solidarytech-volunteer-service'
)
$imageOverrides = [System.Collections.Generic.List[string]]::new()
foreach ($repository in $repositories) {
    $repositoryUri = [string](aws ecr describe-repositories `
        --region $AwsRegion `
        --repository-names $repository `
        --query 'repositories[0].repositoryUri' `
        --output text)
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($repositoryUri)) {
        throw "Repositório ECR não encontrado: $repository"
    }

    aws ecr describe-images `
        --region $AwsRegion `
        --repository-name $repository `
        --image-ids "imageTag=$ImageTag" `
        --query 'imageDetails[0].imageDigest' `
        --output text 1>$null
    if ($LASTEXITCODE -ne 0) {
        throw "Tag $ImageTag não encontrada em $repository."
    }

    $imageOverrides.Add("${repository}=${repositoryUri}:${ImageTag}")
}

$application = [ordered]@{
    apiVersion = 'argoproj.io/v1alpha1'
    kind       = 'Application'
    metadata   = [ordered]@{
        name      = 'solidarytech-aws'
        namespace = 'argocd'
        labels    = [ordered]@{
            'app.kubernetes.io/part-of'    = 'solidarytech'
            'app.kubernetes.io/managed-by' = 'runtime-bootstrap'
        }
    }
    spec       = [ordered]@{
        project     = 'default'
        source      = [ordered]@{
            repoURL        = $RepositoryUrl
            targetRevision = $Revision
            path           = 'gitops/overlays/development'
            kustomize      = [ordered]@{
                images = @($imageOverrides)
            }
        }
        destination = [ordered]@{
            server    = 'https://kubernetes.default.svc'
            namespace = 'solidarytech'
        }
        syncPolicy   = [ordered]@{
            automated   = [ordered]@{
                prune    = $true
                selfHeal = $true
            }
            syncOptions = @(
                'CreateNamespace=true',
                'PrunePropagationPolicy=foreground',
                'RespectIgnoreDifferences=true'
            )
            retry       = [ordered]@{
                limit   = 5
                backoff = [ordered]@{
                    duration    = '10s'
                    factor      = 2
                    maxDuration = '3m'
                }
            }
        }
    }
}

$application |
    ConvertTo-Json -Depth 12 -Compress |
    kubectl apply -f -
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao aplicar a Application solidarytech-aws.'
}

Write-Host 'Application solidarytech-aws aplicada.'
Write-Host "Imagens ECR: 3 overrides com tag $ImageTag (URIs omitidos)."
