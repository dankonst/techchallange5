# Roteiro de apresentação — SolidaryTech

Duração estimada: 15 a 20 minutos.

## 1. Abertura — 1 minuto

**Tela:** capa do relatório.

**Fala sugerida:**

> Esta é a SolidaryTech, uma plataforma que conecta ONGs, doadores e
> voluntários. Organizamos a solução em três microsserviços e tratamos o
> donation-service como Hot Path, porque ele concentra o fluxo mais crítico da
> plataforma.

Apresentar rapidamente o objetivo do hackathon e os pilares utilizados:
Docker, Terraform, Kubernetes, GitOps, observabilidade, SRE, FinOps, ITSM e
continuidade de negócios.

## 2. Arquitetura — 2 minutos

**Tela:** `docs/ARCHITECTURE.md`.

Explicar os três domínios:

- `ngo-service` com PostgreSQL;
- `donation-service` com PostgreSQL e SQS;
- `volunteer-service` com DynamoDB.

Mostrar a progressão Docker Compose → kind de contingência → Amazon EKS.
Destacar que usamos os mesmos artefatos de aplicação e a mesma base Kustomize.

**Fala sugerida:**

> Separamos as dependências por domínio e evitamos compartilhar banco entre os
> serviços. No ambiente local usamos PostgreSQL, DynamoDB Local e LocalStack.
> Na execução AWS, esses componentes foram comprovados como dois RDS privados,
> DynamoDB e SQS/DLQ.

## 3. Terraform e FinOps — 2 minutos

**Tela:** árvore `infrastructure/terraform/` e resumo do plan em
`docs/evidence/03c-terraform-plan/resource-summary.md`.

Mostrar os módulos de networking, EKS, ECR, RDS, SQS, DynamoDB, IAM,
observabilidade e backup.

Apresentar o plano inicial e o plano acadêmico final:

```text
Plan: 70 to add, 0 to change, 0 to destroy.
Plan: 5 to add, 0 to change, 0 to destroy.
Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
No changes. Your infrastructure matches the configuration.
```

Explicar a reutilização das roles acadêmicas, a ausência de criação IAM/OIDC e
a preservação do state.

Na parte de FinOps, destacar as tags `Project`, `Environment`, `CostCenter`,
`ManagedBy`, `Owner` e `Workload`, além dos principais direcionadores: EKS,
nodes, RDS e NAT Gateway.

## 4. Bloqueio do AWS Academy e contingência — 1 minuto

**Tela:** `docs/evidence/00-aws-academy-blocker/aws-cleanup-blocker.png`.

**Fala sugerida:**

> O AWS Academy permaneceu no estado “account is still in cleanup” e adotamos
> kind como contingência. Quando o laboratório voltou, retomamos o state. O
> bloqueio de CreateRole foi contornado com roles acadêmicas existentes, sem
> modificá-las, e concluímos o EKS com zero destroy.

Evitar atribuir uma causa além da mensagem apresentada na tela.

## 5. Cluster Kubernetes — 2 minutos

**Tela:** terminal.

```powershell
$k = "$env:USERPROFILE\.kube\solidarytech-development.config"
kubectl --kubeconfig $k config current-context
kubectl --kubeconfig $k get nodes
kubectl --kubeconfig $k -n solidarytech get deployments,pods,services
```

Mostrar:

- dois nodes `Ready`;
- namespace `solidarytech`;
- três microsserviços `Running`;
- dois Jobs de schema concluídos;
- RDS, SQS e DynamoDB comprovados pelo smoke.

Explicar brevemente probes, requests/limits, execução non-root e
PodDisruptionBudget do `donation-service`.

## 6. GitOps com ArgoCD — 1 minuto e 30 segundos

**Tela:** ArgoCD e, em seguida, terminal.

```powershell
kubectl --kubeconfig $k -n argocd get application solidarytech-aws -o wide
```

Mostrar `Synced`, `Healthy` e operação `Succeeded`.

**Fala sugerida:**

> O estado desejado está organizado em Kustomize. O ArgoCD reconciliou os
> Deployments dos microsserviços a partir de `origin/main`, usando
> `gitops/overlays/development`. Os URIs ECR são injetados em runtime e os
> Secrets não entram no Git.

## 7. Microsserviços e smoke test — 3 minutos

**Tela:** terminal.

```powershell
$env:KUBECONFIG = $k
.\scripts\smoke-aws.ps1
```

Enquanto o teste executa, explicar cada passo:

1. health do NGO, Donation e Volunteer;
2. criação e consulta de ONG;
3. criação e consulta de doação;
4. recebimento do evento na SQS;
5. criação, consulta e leitura direta do voluntário no DynamoDB.

Encerrar a seção mostrando todos os resultados `PASS`.

## 8. Prometheus, Grafana e SRE — 3 minutos

**Tela:** Prometheus e Grafana.

Se os acessos locais precisarem ser reabertos:

```powershell
kubectl --kubeconfig $k `
  -n monitoring port-forward `
  service/monitoring-kube-prometheus-prometheus 19090:9090
```

```powershell
kubectl --kubeconfig $k `
  -n monitoring port-forward service/monitoring-grafana 13000:80
```

No Prometheus, mostrar o target `donation-service` como `up`.

No dashboard `SolidaryTech - Donation SRE`, apresentar:

- tráfego;
- taxa de erro;
- latência P95;
- disponibilidade;
- error budget;
- CPU e memória;
- doações processadas;
- falhas PostgreSQL e SQS.

**Fala sugerida:**

> Definimos SLO de disponibilidade de 99% e P95 abaixo de 500 milissegundos.
> Na janela local registrada, observamos disponibilidade 1, P95 próximo de
> 4,75 milissegundos e consumo zero do error budget. Esses números comprovam a
> instrumentação local, não um benchmark de produção.

Explicar que não existe SLA contratual externo nesta fase.

## 9. CI/CD e segurança — 1 minuto e 30 segundos

**Tela:** `.github/workflows/ci-local.yml`.

Apresentar:

- validação Python;
- `go test` e `go vet`;
- build das três imagens;
- Trivy filesystem e image;
- Kustomize;
- dashboard JSON;
- Terraform fmt e validate.

**Fala sugerida:**

> Validamos estaticamente o workflow e executamos localmente as verificações de
> código, manifests e Terraform. A execução no GitHub ainda não faz parte das
> evidências, por isso não a apresentamos como concluída.

## 10. PCN, ITSM e Disaster Recovery — 1 minuto e 30 segundos

**Tela:** `docs/disaster-recovery/PCN.md` e
`docs/itsm/INCIDENT_LIFECYCLE.md`.

Apresentar:

- estratégia ativo-passivo;
- primária em `us-east-1`;
- secundária configurável;
- RTO de 4 horas e RPO de 24 horas para o Hot Path;
- classificação de incidentes P0 a P3;
- correlação de métricas, falhas de dependência e estado do ArgoCD.

Reforçar que RTO e RPO são metas e que não executamos failover, restauração ou
Velero.

## 11. Limitações e encerramento — 1 minuto

**Tela:** seções 18 e 19 de `docs/FINAL_REPORT.md`.

**Fala sugerida:**

> Comprovamos a SolidaryTech localmente com Docker, Kubernetes, GitOps,
> observabilidade e SRE. A arquitetura AWS permaneceu validada em código e
> plan. Não comprovamos EKS real, execução remota do workflow, tracing
> distribuído, Velero ou failover. Essas limitações estão registradas no
> relatório e orientam a próxima evolução da solução.

Encerrar exibindo o link do repositório e agradecendo.
