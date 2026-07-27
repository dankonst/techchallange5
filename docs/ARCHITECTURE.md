# Arquitetura da SolidaryTech

## Estado da entrega

Organizamos a entrega em duas visões que não devem ser confundidas:

1. **Plataforma local comprovada:** Docker Desktop, kind, ArgoCD,
   kube-prometheus-stack e dependências emuladas.
2. **Arquitetura AWS planejada:** código Terraform modular e plan autenticado
   de development com `70 add / 0 change / 0 destroy`.

Nenhum recurso AWS foi provisionado durante a contingência do AWS Academy.

## Plataforma local comprovada

```mermaid
flowchart LR
  Git[Snapshot Git local] --> Argo[ArgoCD]
  Argo --> K8s[kind solidarytech-local]

  subgraph K8s
    NGO[ngo-service] --> PGN[(PostgreSQL NGO)]
    Donation[donation-service] --> PGD[(PostgreSQL Donation)]
    Donation --> SQS[LocalStack SQS]
    Volunteer[volunteer-service] --> DDB[(DynamoDB Local)]
    Prom[Prometheus] --> Donation
    Grafana[Grafana] --> Prom
  end
```

No overlay `gitops/overlays/local/` usamos valores exclusivamente fictícios,
imagens `:local` e `imagePullPolicy: Never`. Configuramos os Deployments com
UID/GID 10001, seccomp, filesystem raiz somente leitura, capabilities
removidas, probes, requests e limits. O ArgoCD reconciliou o deploy final dos
microsserviços; usamos comandos diretos apenas para instalar a plataforma,
configurar a observabilidade e executar diagnósticos.

## Domínios e dados

| Serviço | Papel | Dependência local | Dependência AWS planejada |
|---|---|---|---|
| NGO | Cadastro de ONGs | PostgreSQL dedicado | RDS PostgreSQL |
| Donation | Hot Path de doações | PostgreSQL + LocalStack SQS | RDS PostgreSQL + SQS/DLQ |
| Volunteer | Cadastro de voluntários | DynamoDB Local | DynamoDB |

O smoke test cria e consulta entidades nos três domínios e confirma o evento de
doação na fila local.

## GitOps

Mantivemos o estado desejado em `gitops/base/` e `gitops/overlays/local/`.
Durante a contingência, disponibilizamos um snapshot Git local ao repo-server
do ArgoCD. Esse snapshot não substitui o repositório remoto e existe apenas no
ambiente de demonstração. A Application comprovou sincronização e saúde sem
aplicarmos diretamente os Deployments com `kubectl apply`.

## Observabilidade e SRE

Instrumentamos o `donation-service` com métricas de requisições/status,
duração, erros, doações processadas e falhas PostgreSQL/SQS. Configuramos o
scraping no Prometheus com um ServiceMonitor. O dashboard
`SolidaryTech - Donation SRE` cobre tráfego, taxa de erro, P95,
disponibilidade, error budget, CPU, memória e falhas.

Os objetivos declarados são disponibilidade de 99% e P95 inferior a 500 ms.
São metas operacionais; a evidência local de cinco minutos não representa
compliance de produção. OpenTelemetry/Jaeger está pendente e não há trace
comprovado.

## Arquitetura AWS comprovada por código e plan

Estruturamos nove módulos Terraform para networking, EKS, ECR, RDS, SQS,
DynamoDB, IAM, observabilidade e backup, com bootstrap S3 separado. O plan
sanitizado de development confirma 70 recursos propostos e controles como RDS
privados, EKS restrito, ECR imutável, SQS com TLS e bucket de backup bloqueado
ao público.

Essa evidência não equivale a `apply`. EKS, RDS, ECR, SQS, DynamoDB, IAM, S3,
CloudWatch e demais recursos continuam não provisionados.

## Continuidade

Adotamos a estratégia ativo-passivo. `us-east-1` é a região primária e a
região secundária deve ser informada por `aws_region` em uma instância isolada
do root production, com state, CIDRs e nomes próprios. Os módulos são
reutilizáveis, mas ainda não implementamos replicação cross-region ou failover
automatizado. Registramos RTO, RPO e procedimento em
`docs/disaster-recovery/`.

## Segurança e limitações

- Nenhum secret real foi salvo; valores do overlay local são fictícios.
- IRSA, Secrets Manager, KMS e acesso privado existem apenas no desenho
  Terraform.
- O workflow da contingência não publica no ECR.
- Tracing, execução remota do workflow, Velero e failover permanecem pendentes.
- O cluster kind é evidência funcional, não evidência de EKS.

Mantivemos o desenho AWS detalhado em
`docs/architecture/AWS_INFRASTRUCTURE.md`.
