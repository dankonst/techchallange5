# SolidaryTech

A SolidaryTech conecta ONGs, doadores e voluntários por meio de três
microsserviços. Desenvolvemos este projeto no Hackathon da Fase 5 da Pós-Tech
FIAP com foco em conteinerização, infraestrutura como código, Kubernetes,
GitOps, observabilidade, SRE, FinOps, ITSM e continuidade de negócios.

O `donation-service` é o **Hot Path** da plataforma. Por isso, concentramos
nele a instrumentação, os indicadores de confiabilidade e os objetivos de
serviço.

## Estado da entrega

Comprovamos a aplicação em dois ambientes locais:

- Docker Compose, com os três serviços executando como usuário não root;
- cluster kind `solidarytech-local`, com ArgoCD, Prometheus e Grafana.

No Kubernetes, validamos os três microsserviços em estado `Running`, dois
PostgreSQL independentes, DynamoDB Local, LocalStack/SQS e o fluxo completo de
criação e consulta de ONGs, doações e voluntários. O ArgoCD reconciliou a
aplicação como `Synced` e `Healthy`.

Também estruturamos a infraestrutura AWS em módulos Terraform. Executamos
`terraform fmt`, `terraform validate` e um plan autenticado de development com
`70 add, 0 change e 0 destroy`.

O AWS Academy permaneceu bloqueado no estado `account is still in cleanup`
durante a janela final de execução. Mantivemos a infraestrutura AWS como código
validado e planejado e utilizamos Kubernetes local como contingência técnica.
Não provisionamos EKS, RDS, ECR ou qualquer outro recurso AWS.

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
- Kubernetes com kind;
- Kustomize e ArgoCD;
- Terraform;
- GitHub Actions e Trivy;
- PostgreSQL, DynamoDB Local e LocalStack;
- Prometheus e Grafana;
- documentação de SRE, FinOps, ITSM, PCN e Disaster Recovery.

OpenTelemetry/Jaeger e Velero ficaram preparados apenas como evolução. Não os
implantamos nem apresentamos traces, backups ou restaurações como evidência.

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
- `gitops/argocd/applications/solidarytech-local.yaml`.

O overlay local utiliza imagens `:local`, dependências locais e valores
fictícios. Os Deployments possuem probes, requests/limits, ServiceAccounts e
security context non-root. O `donation-service` também possui
PodDisruptionBudget.

O smoke test do cluster pode ser repetido com o kubeconfig local dedicado:

```powershell
$k = "$env:USERPROFILE\.kube\solidarytech-local.config"
Get-Content -Raw -Encoding UTF8 scripts/smoke-local.py |
  kubectl --kubeconfig $k --context kind-solidarytech-local `
    -n solidarytech exec -i deployment/volunteer-service -- `
    env PYTHONIOENCODING=utf-8 python -
```

## Terraform sem provisionamento

Mantivemos o código validado em `infrastructure/terraform/`. Para repetir as
verificações locais:

```powershell
terraform fmt -recursive -check infrastructure/terraform
terraform -chdir=infrastructure/terraform/bootstrap validate
terraform -chdir=infrastructure/terraform/environments/development validate
terraform -chdir=infrastructure/terraform/environments/production validate
```

Esses comandos não provisionam recursos. `terraform apply` e
`terraform destroy` exigem autorização e uma sessão AWS válida.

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
