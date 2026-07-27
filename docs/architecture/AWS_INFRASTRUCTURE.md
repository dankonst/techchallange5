# Infraestrutura AWS planejada

## Escopo e estado

Esta arquitetura representa o código Terraform e o plan autenticado de
development produzido antes do bloqueio atual. O plan sanitizado resultou em
`70 add / 0 change / 0 destroy`; nenhum `apply`, bootstrap ou recurso AWS foi
executado. A contingência de 2026-07-27 validou Kubernetes e observabilidade
somente no kind local.

Development é o ambiente de demonstração. Production mantém a mesma interface,
mas seus valores ainda dependem de validação financeira, aprovação executiva,
capacidade, RTO/RPO e requisitos de segurança.

## Diagrama

```mermaid
flowchart TB
  Users[Usuários futuros] --> LB[Load Balancer futuro]
  CICD[CI/CD futuro] --> ECR[ECR<br/>3 repositórios imutáveis]

  subgraph AWS[Conta AWS]
    subgraph VPC[VPC por ambiente]
      IGW[Internet Gateway]

      subgraph Public[Sub-redes públicas]
        NAT[NAT Gateway<br/>1 em dev / por AZ em prod]
        LB
      end

      subgraph Private[Sub-redes privadas]
        subgraph EKS[Amazon EKS]
          NG[Node group gerenciado]
          NGO[ngo-service]
          DON[donation-service]
          VOL[volunteer-service]
          NG --> NGO
          NG --> DON
          NG --> VOL
        end

        RDSN[(RDS PostgreSQL<br/>NGO)]
        RDSD[(RDS PostgreSQL<br/>Donation)]
      end

      IGW --> Public
      Private --> NAT --> IGW
      LB --> NGO
      LB --> DON
      LB --> VOL
      NGO --> RDSN
      DON --> RDSD
    end

    DON --> SQS[SQS Donations]
    SQS --> DLQ[SQS DLQ]
    VOL --> DDB[(DynamoDB Volunteers)]
    EKS --> CW[CloudWatch Logs]
    EKS --> S3[(S3 Velero)]
    SM[Secrets Manager<br/>credenciais RDS] --> NGO
    SM --> DON
    ECR --> NG
    OIDC[EKS OIDC / IRSA] --> NGO
    OIDC --> DON
    OIDC --> VOL
    OIDC --> S3
  end
```

O load balancer está indicado apenas como dependência futura. Ele não é criado
na Fase 3A porque sua implementação depende dos manifests e do controller da
fase Kubernetes.

## Rede

O módulo de networking cria VPC, Internet Gateway, route tables e um par de
sub-redes pública/privada por zona. As sub-redes recebem tags de descoberta do
EKS e dos load balancers.

- Development: duas zonas e um NAT Gateway compartilhado.
- Production: três zonas e um NAT Gateway por zona.
- NAT pode ser desabilitado.
- Sem NAT, as sub-redes privadas não têm rota padrão externa. EKS só deve ser
  criado nesse modo depois de adicionar VPC Endpoints para ECR, S3, STS,
  CloudWatch e demais APIs necessárias, ou outra saída controlada.

O endpoint EKS é privado por padrão. O endpoint público exige habilitação
explícita e uma allowlist diferente de `0.0.0.0/0`.

## Computação e imagens

O EKS usa secrets criptografados por KMS, OIDC para IRSA, EKS Access API,
IMDSv2 obrigatório e node group gerenciado em sub-redes privadas. Fargate não
é usado.

Development começa com dois nodes `t3.medium`, capacidade suficiente para o
MVP inicial, mas precisa ser medida quando ArgoCD, Prometheus, Grafana,
OpenTelemetry e Velero forem instalados. Production parte de três
`t3.large`. Spot é opcional nos dois ambientes.

Os três ECR têm nomes fixos solicitados, tags imutáveis, scan no push,
criptografia e lifecycle. Eles são compartilhados na conta e pertencem ao
state de development, evitando dois states controlando o mesmo recurso.

## Dados e mensageria

- NGO e Donation usam instâncias RDS PostgreSQL separadas, privadas e
  criptografadas.
- O security group do RDS aceita 5432 somente do security group dos workloads.
- Senhas são geradas e mantidas pelo RDS no Secrets Manager; outputs contêm
  apenas ARNs.
- Volunteer usa DynamoDB `PAY_PER_REQUEST`, chave simples
  `volunteer_id` e nenhum GSI especulativo.
- Donation publica na fila SQS criptografada, com redrive para DLQ.
- As filas negam tráfego sem TLS.

Production habilita Multi-AZ, PITR, proteção contra exclusão, snapshot final e
retenções maiores. Development prioriza custo e recuperação demonstrável.

## IAM e secrets

Não existem access keys para Pods. OIDC/IRSA restringe cada role ao namespace e
service account exatos:

| Workload | Permissões |
|---|---|
| `donation-service` | `sqs:SendMessage` na fila principal e leitura do secret Donation |
| `ngo-service` | leitura do secret NGO |
| `volunteer-service` | `DescribeTable`, `PutItem` e `Scan` na tabela Volunteers |
| `velero` | bucket exclusivo e ações EC2 necessárias a snapshots |

Administradores do EKS devem ser informados por ARN fora do repositório.
Secrets não serão copiados para manifests Kubernetes.

## Backup e observabilidade

O módulo de backup cria somente S3 e IAM para a instalação futura do Velero. O
bucket é globalmente único por conta/região, versionado, criptografado,
bloqueado ao público e possui lifecycle configurável. Velero não é instalado.

CloudWatch recebe log groups básicos e, quando habilitado, logs do control
plane. Prometheus, Grafana, o dashboard e alertas foram implementados apenas no
cluster local. OpenTelemetry/Jaeger e a integração dessas ferramentas com EKS
permanecem pendentes.

## Tags

O provider aplica globalmente:

```text
Project     = SolidaryTech
Environment = development | production
CostCenter  = NGO-Core
ManagedBy   = Terraform
Owner       = Postech-Team
Workload    = SolidaryTech
```

Rotas, associações de route table, regras individuais de security group,
anexos IAM, documentos de política e políticas auxiliares não aceitam tags
próprias. Seus recursos pais permanecem identificados.
