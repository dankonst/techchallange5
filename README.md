# SolidaryTech

A SolidaryTech conecta ONGs, doadores e voluntários por meio de três
microsserviços. Desenvolvemos este projeto no Hackathon da Fase 5 da Pós-Tech
FIAP com foco em conteinerização, infraestrutura como código, Kubernetes,
GitOps, observabilidade, SRE, FinOps, ITSM e continuidade de negócios.

O `donation-service` é o **Hot Path** da plataforma. Por isso, concentramos
nele a instrumentação, os indicadores de confiabilidade e os objetivos de
serviço.

## Estado da entrega

Comprovamos a aplicação em três execuções:

- Docker Compose, com os três serviços executando como usuário não root;
- cluster kind `solidarytech-local`, preservado como contingência;
- Amazon EKS 1.34, com dois nodes `Ready`, ArgoCD, Prometheus e Grafana.

No Kubernetes, validamos os três microsserviços em estado `Running`, dois
PostgreSQL independentes, DynamoDB Local, LocalStack/SQS e o fluxo completo de
criação e consulta de ONGs, doações e voluntários. O ArgoCD reconciliou a
aplicação como `Synced` e `Healthy`.

Depois da contingência inicial causada por `account is still in cleanup`, o
AWS Academy voltou. O primeiro apply preservou 50 recursos e parou na restrição
esperada de `iam:CreateRole`. Reutilizamos roles acadêmicas compatíveis,
auditamos um novo plano com `5 add, 0 change e 0 destroy` e concluímos o EKS sem
criar ou modificar roles IAM.

O ambiente AWS validado contém VPC, sub-redes, NAT Gateway, três ECR, EKS,
dois RDS PostgreSQL privados, SQS/DLQ, DynamoDB, S3 e CloudWatch. As imagens
foram publicadas com a tag `aws-8988747`; a Application `solidarytech-aws`
ficou `Synced`, `Healthy` e `Succeeded`; e o smoke test confirmou PostgreSQL,
SQS e DynamoDB reais. O plan final do Terraform retornou `No changes`.

No AWS Academy, os nodes de development usam sub-redes públicas e os workloads
Donation/Volunteer recebem credenciais temporárias por Secret Kubernetes. Essa
é uma exceção acadêmica: production preserva nodes privados e IRSA.

Permanecem pendentes a execução remota do workflow no GitHub, distributed
tracing, Velero e o teste de restauração, failover real, ambiente secundário e
a execução dos roots Terraform de production e bootstrap.

## Microsserviços

| Serviço | Responsabilidade | Persistência/mensageria |
|---|---|---|
| `ngo-service` | Cadastro e consulta de ONGs | PostgreSQL |
| `donation-service` | Processamento de doações | PostgreSQL e SQS |
| `volunteer-service` | Cadastro e consulta de voluntários | DynamoDB |

O código está em `applications/<serviço>/src/`. As imagens usam versões fixas,
healthchecks e UID/GID 10001.

## Componentes principais

- Docker e Docker Compose;
- Kubernetes com kind e Amazon EKS;
- Kustomize e ArgoCD;
- Terraform;
- GitHub Actions e Trivy;
- PostgreSQL/DynamoDB/SQS locais e serviços gerenciados AWS;
- Prometheus e Grafana;
- documentação de SRE, FinOps, ITSM, PCN e Disaster Recovery.

OpenTelemetry/Jaeger e Velero permanecem como evoluções documentadas. Não
mantemos manifests incompletos nem apresentamos traces, backups ou
restaurações como evidência.

## Execução com Docker Compose

Os valores de `.env.example` são fictícios e exclusivos do ambiente local:

```powershell
Copy-Item .env.example .env
.\scripts\start-local.ps1
.\scripts\smoke-local.ps1
```

Em shell:

```sh
cp .env.example .env
sh scripts/start-local.sh
sh scripts/smoke-local.sh
```

Para parar o Compose sem remover volumes:

```powershell
.\scripts\stop-local.ps1
```

O reset explícito dos dados locais usa
`.\scripts\stop-local.ps1 -Volumes`.

### Endpoints do Compose

| Componente | Endereço |
|---|---|
| NGO | `http://localhost:8081` |
| Donation | `http://localhost:8082` |
| Volunteer | `http://localhost:8083` |
| PostgreSQL NGO | `localhost:5433` |
| PostgreSQL Donation | `localhost:5434` |
| DynamoDB Local | `http://localhost:8000` |
| LocalStack | `http://localhost:4566` |

## Kubernetes e GitOps

Organizamos os manifests em:

- `gitops/base/`;
- `gitops/overlays/local/`;
- `gitops/overlays/development/`;
- `gitops/argocd/applications/solidarytech-local.yaml`.

O overlay local utiliza imagens `:local`, dependências locais e valores
fictícios. Os Deployments possuem probes, requests/limits, ServiceAccounts e
security context non-root. O `donation-service` também possui
PodDisruptionBudget.

No EKS, os Secrets são criados fora do Git:

```powershell
$env:KUBECONFIG = "$env:USERPROFILE\.kube\solidarytech-development.config"
.\scripts\bootstrap-aws-academy-secrets.ps1
.\scripts\bootstrap-aws-argocd-application.ps1
.\scripts\smoke-aws.ps1
```

O primeiro script exige credenciais temporárias no ambiente e não imprime nem
versiona os valores. Em produção, os workloads devem usar IRSA.

O smoke test do cluster pode ser repetido com o kubeconfig local dedicado:

```powershell
$k = "$env:USERPROFILE\.kube\solidarytech-local.config"
Get-Content -Raw -Encoding UTF8 scripts/smoke-local.py |
  kubectl --kubeconfig $k --context kind-solidarytech-local `
    -n solidarytech exec -i deployment/volunteer-service -- `
    env PYTHONIOENCODING=utf-8 python -
```

## Terraform

Mantivemos o código validado em `infrastructure/terraform/`. Para repetir as
verificações locais:

```powershell
terraform fmt -recursive -check infrastructure/terraform
terraform -chdir=infrastructure/terraform/bootstrap validate
terraform -chdir=infrastructure/terraform/environments/development validate
terraform -chdir=infrastructure/terraform/environments/production validate
```

Esses comandos de validação não provisionam recursos. O apply autorizado de
development já foi executado e convergiu para `No changes`. Production,
bootstrap e `terraform destroy` não foram executados.

## Documentação e evidências

- [Relatório final](docs/FINAL_REPORT.md)
- [Arquitetura](docs/ARCHITECTURE.md)
- [Plano de execução](docs/EXECUTION_PLAN.md)
- [Decisões arquiteturais](docs/DECISIONS.md)
- [Checklist de evidências](docs/EVIDENCE_CHECKLIST.md)
- [Checklist de entrega](docs/DELIVERY_CHECKLIST.md)
- [SRE do donation-service](docs/sre/SRE.md)
- [FinOps](docs/finops/FINOPS.md)
- [Ciclo de incidentes](docs/itsm/INCIDENT_LIFECYCLE.md)
- [Plano de Continuidade de Negócio](docs/disaster-recovery/PCN.md)
- [Warm Standby](docs/disaster-recovery/WARM_STANDBY.md)
- [Roteiro do vídeo](docs/video/ROTEIRO.md)
- [Evidências da execução](docs/evidence/)

Não versionamos credenciais, `.env`, state, tfvars locais, planos binários,
kubeconfig ou tokens de ferramentas.
