# SolidaryTech

## Relatório final do Hackathon — Fase 5

Pós-Tech FIAP<br>
Cloud Architecture<br>
27 de julho de 2026

---

## 1. Capa

**Projeto:** SolidaryTech<br>
**Tema:** Plataforma de doações, ONGs e voluntariado<br>
**Hot Path:** `donation-service`<br>
**Região AWS principal proposta:** `us-east-1`<br>
**Ambiente demonstrado:** Docker Compose e Kubernetes local com kind

## 2. Integrantes, RMs e usernames

| Integrante | RM | GitHub |
|---|---|---|
| Daniel Freire | Não informado nos artefatos do projeto | [@dankonst](https://github.com/dankonst) |


## 3. Resumo executivo

Estruturamos a SolidaryTech para conectar ONGs, doadores e voluntários com três
microsserviços independentes. A solução combina conteinerização, infraestrutura
como código, Kubernetes, GitOps, observabilidade e práticas de confiabilidade.

Comprovamos a aplicação em Docker Compose e em um cluster kind local. No
Kubernetes, o ArgoCD reconciliou os três microsserviços como `Synced` e
`Healthy`; o smoke test validou saúde, gravação, consulta e publicação de
eventos; e o Prometheus/Grafana mostrou os indicadores do
`donation-service`.

Também validamos a infraestrutura Terraform e produzimos um plan autenticado
de development com `70 add, 0 change e 0 destroy`. Durante a janela final, o
AWS Academy permaneceu bloqueado no estado `account is still in cleanup`.
Mantivemos a infraestrutura AWS como código validado e planejado e utilizamos
Kubernetes local como contingência técnica. Nenhum recurso AWS foi
provisionado.

## 4. Contexto da SolidaryTech

A plataforma atende três jornadas:

1. cadastro e consulta de ONGs;
2. registro de doações e publicação do evento correspondente;
3. cadastro e consulta de voluntários vinculados a uma ONG.

Definimos o `donation-service` como Hot Path porque uma falha nesse fluxo afeta
diretamente a finalidade da plataforma. Por isso, priorizamos sua persistência,
mensageria, métricas, dashboard, SLI, SLO e runbook.

## 5. Arquitetura proposta

Separamos a arquitetura em duas visões coerentes:

- **ambiente comprovado:** Docker Compose e cluster kind
  `solidarytech-local`;
- **ambiente AWS proposto:** Amazon EKS, ECR, RDS, SQS, DynamoDB, IAM,
  CloudWatch e S3 modelados em Terraform.

No ambiente local, usamos PostgreSQL para NGO e Donation, DynamoDB Local para
Volunteer e LocalStack para SQS. No desenho AWS, esses componentes correspondem
a RDS PostgreSQL, DynamoDB e SQS/DLQ.

O estado desejado do Kubernetes está em Kustomize e é reconciliado pelo ArgoCD.
Prometheus coleta o `donation-service`, enquanto o Grafana apresenta o
dashboard SRE.

Detalhamos a arquitetura em [ARCHITECTURE.md](ARCHITECTURE.md) e
[AWS_INFRASTRUCTURE.md](architecture/AWS_INFRASTRUCTURE.md).

## 6. Microsserviços

| Serviço | Responsabilidade | Dependência principal |
|---|---|---|
| `ngo-service` | Cadastrar e consultar ONGs | PostgreSQL |
| `donation-service` | Registrar doações e publicar eventos | PostgreSQL e SQS |
| `volunteer-service` | Cadastrar e consultar voluntários | DynamoDB |

Construímos as três imagens com versões fixas, healthchecks e execução como
UID/GID 10001. No Kubernetes, aplicamos probes, requests/limits, seccomp,
filesystem raiz somente leitura e remoção de capabilities. O
`donation-service` também possui PodDisruptionBudget.

## 7. Docker e execução local

Comprovamos no Docker Compose:

- build das três imagens;
- execução non-root;
- healthchecks;
- dois PostgreSQL independentes;
- DynamoDB Local;
- fila SQS no LocalStack;
- smoke test dos três domínios;
- persistência após reinicialização dos containers.

As evidências estão em [docs/evidence/02-docker/](evidence/02-docker/).

## 8. Infraestrutura como código

Estruturamos o Terraform em módulos reutilizáveis para:

- networking;
- EKS;
- ECR;
- RDS;
- SQS;
- DynamoDB;
- IAM;
- observabilidade;
- backup.

Mantivemos bootstrap, development e production separados. Validamos os três
roots com `terraform fmt` e `terraform validate`.

Antes do bloqueio final do laboratório, executamos um plan autenticado de
development. O resultado foi:

```text
Plan: 70 to add, 0 to change, 0 to destroy.
```

O plan confirma a intenção de criação e os controles previstos, mas não
comprova recursos implantados. Não executamos `terraform apply` nem
`terraform destroy`.

## 9. Kubernetes e GitOps

Criamos o cluster kind `solidarytech-local` com Kubernetes v1.35.0. O node
`solidarytech-local-control-plane` permaneceu em estado `Ready`.

No namespace `solidarytech`, comprovamos:

- `ngo-service`, `donation-service` e `volunteer-service` em `Running`;
- PostgreSQL NGO e Donation em `Running`;
- DynamoDB Local e LocalStack em `Running`;
- Jobs de inicialização da tabela e da fila em `Complete`;
- Services internos para todos os componentes.

O ArgoCD v3.4.2 reconciliou a Application `solidarytech-local` a partir de um
snapshot Git local usado na contingência. O estado final foi `Synced`,
`Healthy` e `Succeeded`. Implantamos os microsserviços pelo fluxo GitOps, não
por aplicação direta dos Deployments.

O smoke test comprovou:

1. health, criação e consulta de ONG;
2. health, criação e consulta de doação;
3. recebimento do evento na fila SQS local;
4. health, criação e consulta de voluntário.

## 10. CI/CD e DevSecOps

Criamos o workflow `.github/workflows/ci-local.yml` com gatilhos para push,
pull request e execução manual. Ele contém:

- validação Python e `pip check`;
- `go test` e `go vet`;
- build das três imagens;
- Trivy para filesystem e imagens;
- renderização Kustomize;
- validação do dashboard;
- `terraform fmt` e `terraform validate`.

Validamos estaticamente o YAML com actionlint e executamos localmente as
verificações de Python, Go, Kustomize, JSON e Terraform. O Trivy está
configurado com uma referência fixa, mas não executamos o workflow no GitHub
nem apresentamos uma execução remota como evidência.

## 11. Observabilidade

Instalamos o kube-prometheus-stack 86.0.0 no cluster local. Prometheus,
Grafana, Prometheus Operator, kube-state-metrics e node-exporter ficaram em
estado `Running`.

Instrumentamos o `donation-service` com:

- total de requisições por método, rota e status;
- duração das requisições;
- erros da aplicação;
- doações processadas;
- falhas PostgreSQL;
- falhas SQS.

O ServiceMonitor encontrou o target `donation-service` como `up`. O dashboard
`SolidaryTech - Donation SRE` apresenta tráfego, taxa de erro, P95,
disponibilidade, error budget, CPU, memória, doações e falhas.

## 12. SRE: SLI, SLO, SLA e Error Budget

Definimos os seguintes objetivos para o Hot Path:

| Indicador | Definição | Objetivo |
|---|---|---|
| SLI de disponibilidade | requisições não-5xx / total, sem `/metrics` | medir continuamente |
| SLO de disponibilidade | proporção de sucesso | 99% |
| SLI de latência | P95 da duração HTTP | medir continuamente |
| SLO de latência | P95 | abaixo de 500 ms |
| Error budget | indisponibilidade permitida | 1% |

Não estabelecemos um SLA contratual externo. Tratamos os SLOs como objetivos
internos e evitamos apresentá-los como compromisso comercial.

Na janela local registrada de cinco minutos, observamos:

- disponibilidade: `1`;
- P95: aproximadamente `4,75 ms`;
- consumo do error budget: `0%`.

Esses valores comprovam a instrumentação no instante do teste. Eles não
representam benchmark de produção nem uma janela mensal de conformidade.

## 13. FinOps

Aplicamos no provider as tags:

- `Project`;
- `Environment`;
- `CostCenter`;
- `ManagedBy`;
- `Owner`;
- `Workload`.

Mapeamos EKS, nodes, RDS e NAT Gateway como principais direcionadores de custo.
Também registramos retenção de logs, lifecycle de imagens, capacidade on-demand
e custo da região passiva como pontos de governança.

Como não provisionamos a AWS, não registramos valores de fatura ou custos
realizados. O plan permite analisar a composição da solução, mas não substitui
uma estimativa comercial.

## 14. ITSM e AIOps

Definimos o ciclo:

```text
evento → detecção → correlação → registro → classificação → resposta
       → recuperação → validação → encerramento → revisão
```

Classificamos incidentes de P0 a P3 e documentamos papéis, registro mínimo,
comunicação e revisão pós-incidente. Para o `donation-service`, correlacionamos
tráfego, erros, latência, falhas PostgreSQL/SQS, recursos dos Pods e estado do
ArgoCD.

O dashboard e os alertas suportam detecção e diagnóstico. Não implementamos
correlação preditiva, abertura automática de tickets ou outras automações
AIOps.

## 15. Plano de Continuidade de Negócios

Definimos o fluxo de doações como prioridade P0 no PCN. Os objetivos iniciais
são:

| Escopo | RTO alvo | RPO alvo |
|---|---:|---:|
| Donation, PostgreSQL Donation e fila | 4 horas | 24 horas |
| NGO e PostgreSQL NGO | 8 horas | 24 horas |
| Volunteer e DynamoDB | 12 horas | 24 horas |

Esses valores são metas declaradas e ainda não foram medidos em nuvem.
Documentamos critérios de ativação, papéis, sequência de recuperação, failback
e calendário de testes em
[PCN.md](disaster-recovery/PCN.md).

## 16. Disaster Recovery

Adotamos a estratégia ativo-passivo:

- região primária `us-east-1`;
- região secundária configurável;
- roots e states isolados;
- módulos Terraform reutilizáveis;
- promoção manual;
- reconciliação dos workloads pelo ArgoCD.

Preparamos o procedimento de warm standby em
[WARM_STANDBY.md](disaster-recovery/WARM_STANDBY.md). Não criamos um ambiente
secundário, não configuramos replicação cross-region e não executamos failover
ou restauração.

## 17. Evidências

| Tema | Evidência |
|---|---|
| Bloqueio do AWS Academy | [aws-cleanup-blocker.png](evidence/00-aws-academy-blocker/aws-cleanup-blocker.png) |
| Docker Compose | [docs/evidence/02-docker/](evidence/02-docker/) |
| Terraform | [docs/evidence/03-terraform/](evidence/03-terraform/) |
| Preflight AWS Academy | [docs/evidence/03b-aws-academy/](evidence/03b-aws-academy/) |
| Terraform plan | [docs/evidence/03c-terraform-plan/](evidence/03c-terraform-plan/) |
| Kubernetes e smoke | [docs/evidence/04-kubernetes-local/](evidence/04-kubernetes-local/) |
| CI/CD local | [local-validation.txt](evidence/05-cicd/local-validation.txt) |
| ArgoCD | [docs/evidence/06-argocd-local/](evidence/06-argocd-local/) |
| Prometheus e Grafana | [docs/evidence/07-observability/](evidence/07-observability/) |
| SRE | [docs/evidence/08-sre/](evidence/08-sre/) |
| Validação final | [summary.txt](evidence/12-final-validation/summary.txt) |

### Bloqueio registrado

![AWS Academy em estado account is still in cleanup](evidence/00-aws-academy-blocker/aws-cleanup-blocker.png)

## 18. Limitações encontradas

Preparamos, mas não comprovamos em ambiente real:

- provisionamento AWS;
- Amazon EKS;
- execução do workflow no GitHub;
- distributed tracing com OpenTelemetry/Jaeger;
- Velero, backup e restauração;
- failover ativo-passivo;
- restauração em região secundária.

O AWS Academy permaneceu bloqueado em `account is still in cleanup` durante a
janela final. Não atribuímos o bloqueio a uma causa específica além da mensagem
observada.

## 19. Conclusão

Comprovamos a SolidaryTech localmente com Docker, Kubernetes, GitOps,
observabilidade e SRE, e mantivemos a arquitetura AWS validada em Terraform.
As limitações de nuvem, tracing e recuperação permanecem explícitas para uma
próxima etapa.

## 20. Links do repositório e do vídeo

- Repositório: [github.com/dankonst/techchallange5](https://github.com/dankonst/techchallange5)
- Vídeo: ainda não publicado na data de consolidação deste relatório.
