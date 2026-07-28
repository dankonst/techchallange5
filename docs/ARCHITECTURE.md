# Arquitetura da SolidaryTech

## Estado da entrega

A entrega possui três visões comprovadas:

1. **Docker Compose local:** aplicações e dependências executadas em containers.
2. **Contingência Kubernetes local:** kind, ArgoCD, Prometheus, Grafana,
   PostgreSQL, DynamoDB Local e LocalStack/SQS.
3. **Development AWS:** EKS, ECR, RDS, SQS/DLQ, DynamoDB, S3, NAT,
   CloudWatch, ArgoCD e observabilidade.

O bloqueio inicial `account is still in cleanup` motivou a contingência local.
Quando o laboratório voltou, o provisionamento foi retomado. A restrição
`iam:CreateRole` exigiu reutilizar duas roles acadêmicas; nenhum recurso
existente foi destruído.

## Plataforma AWS comprovada

```mermaid
flowchart LR
  Git[GitHub main] --> Argo[ArgoCD 3.4.2]
  Argo --> EKS[Amazon EKS 1.34]
  ECR[ECR: 3 imagens] --> EKS

  subgraph EKS
    NGO[ngo-service]
    Donation[donation-service]
    Volunteer[volunteer-service]
    Prom[Prometheus] --> Donation
    Grafana[Grafana] --> Prom
  end

  NGO --> RDSN[(RDS PostgreSQL NGO)]
  Donation --> RDSD[(RDS PostgreSQL Donation)]
  Donation --> SQS[SQS + DLQ]
  Volunteer --> DDB[(DynamoDB)]
```

O cluster e o managed node group ficaram `ACTIVE`; os dois nodes ficaram
`Ready`. Os três Deployments foram reconciliados pelo ArgoCD a partir de
`gitops/overlays/development/` e ficaram `Available`. O smoke test comprovou
health, gravação e consulta dos três domínios, evento SQS e leitura direta no
DynamoDB.

### Exceções do AWS Academy

- control plane e nodes reutilizam roles acadêmicas compatíveis;
- development não cria OIDC nem roles IRSA;
- nodes de development usam duas sub-redes públicas com
  `map_public_ip_on_launch=true`;
- os dois RDS permanecem privados;
- Donation e Volunteer recebem credenciais temporárias pelo Secret
  `solidarytech-aws-academy-runtime`;
- NGO recebe apenas a URL de banco via `solidarytech-database-secrets`.

Essas decisões não são padrões de produção. Production mantém nodes privados e
IRSA, sem access keys nos Pods.

## Plataforma local preservada

```mermaid
flowchart LR
  GitLocal[Snapshot Git local] --> ArgoLocal[ArgoCD]
  ArgoLocal --> Kind[kind solidarytech-local]

  subgraph Kind
    NGOL[ngo-service] --> PGN[(PostgreSQL NGO)]
    DonationL[donation-service] --> PGD[(PostgreSQL Donation)]
    DonationL --> SQSL[LocalStack SQS]
    VolunteerL[volunteer-service] --> DDBL[(DynamoDB Local)]
  end
```

O container `solidarytech-local-control-plane` permaneceu em execução durante a
migração. O overlay local usa imagens `:local`, valores fictícios e
`imagePullPolicy: Never`.

## Domínios e dados

| Serviço | Papel | Local | AWS comprovada |
|---|---|---|---|
| NGO | Cadastro de ONGs | PostgreSQL dedicado | RDS PostgreSQL privado |
| Donation | Hot Path de doações | PostgreSQL + LocalStack SQS | RDS PostgreSQL privado + SQS/DLQ |
| Volunteer | Cadastro de voluntários | DynamoDB Local | DynamoDB |

## GitOps

O estado desejado comum está em `gitops/base/`. Os overlays separam:

- `gitops/overlays/local/`: dependências emuladas e valores fictícios;
- `gitops/overlays/development/`: EKS e serviços AWS reais.

Os URIs ECR contêm Account ID e, por isso, são injetados somente no objeto
Application em runtime. O Git mantém a tag imutável e não contém credenciais,
Account ID, tfvars, state, plano binário ou kubeconfig.

## Observabilidade e SRE

O kube-prometheus-stack 86.0.0 executa no EKS. O ServiceMonitor encontrou um
target do `donation-service` como `up`; o Prometheus carregou duas regras SLO; e
o Grafana respondeu com banco `ok`. O dashboard
`SolidaryTech - Donation SRE` é provisionado por ConfigMap.

Os objetivos declarados são disponibilidade de 99%, P95 inferior a 500 ms e
error budget de 1%. Eles são metas operacionais, não SLA contratual.
OpenTelemetry/Jaeger continua pendente e não há trace distribuído comprovado.

## Infraestrutura como código

Os módulos Terraform cobrem networking, EKS, ECR, RDS, SQS, DynamoDB, IAM,
observabilidade e backup. O plano acadêmico final foi auditado com
`5 add / 0 change / 0 destroy`, sem criação IAM/OIDC. O apply concluiu os cinco
recursos e o plan posterior retornou `No changes`.

O bucket S3 de backup foi criado, mas Velero não foi instalado e nenhum restore
foi testado.

## Continuidade e limitações

O desenho ativo-passivo, RTO/RPO e procedimentos de failover permanecem
documentados. Não foram comprovados:

- execução remota do workflow GitHub Actions;
- tracing distribuído;
- Velero e restauração;
- failover real ou região secundária;
- SLA de produção.

Uma access entry de uma conta acadêmica anterior foi preservada por proibição
de exclusão e deve ser removida em uma janela autorizada.

Detalhes: [AWS_INFRASTRUCTURE.md](architecture/AWS_INFRASTRUCTURE.md).
