# Infraestrutura AWS — development comprovado

## Escopo e estado

Esta arquitetura representa o código Terraform e o ambiente development
provisionado após a contingência. O primeiro plan autenticado possuía
`70 add / 0 change / 0 destroy`. O apply criou 50 recursos e parou na restrição
`iam:CreateRole`; o state foi preservado. Depois da reutilização das roles
acadêmicas, o plano final auditado possuía `5 add / 0 change / 0 destroy` e o
apply concluiu o EKS. O plan pós-apply retornou `No changes`.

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
    OIDC[OIDC / IRSA<br/>production] --> NGO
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

Na exceção AWS Academy, somente o node group de development usa as duas
sub-redes públicas com `map_public_ip_on_launch=true`. O control plane e os RDS
continuam associados às sub-redes privadas. Production preserva nodes privados.

## Computação e imagens

O EKS usa secrets criptografados por KMS, EKS Access API, IMDSv2 obrigatório e
node group gerenciado. No development acadêmico, OIDC/IRSA foi desabilitado por
falta de `iam:CreateOpenIDConnectProvider`; production mantém OIDC, IRSA e nodes
privados. Fargate não é usado.

Development executa com dois nodes `t3.medium`, nos quais ArgoCD, Prometheus e
Grafana foram validados. OpenTelemetry e Velero não foram instalados. Production parte de três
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

Em production, não existem access keys para Pods. OIDC/IRSA restringe cada role
ao namespace e service account exatos:

| Workload | Permissões |
|---|---|
| `donation-service` | `sqs:SendMessage` na fila principal e leitura do secret Donation |
| `ngo-service` | leitura do secret NGO |
| `volunteer-service` | `DescribeTable`, `PutItem` e `Scan` na tabela Volunteers |
| `velero` | bucket exclusivo e ações EC2 necessárias a snapshots |

No AWS Academy, as roles do cluster e dos nodes foram reutilizadas e não foram
modificadas. As credenciais temporárias da sessão são criadas fora do Git no
Secret `solidarytech-aws-academy-runtime`, referenciado somente por Donation e
Volunteer. As conexões RDS ficam em `solidarytech-database-secrets`; NGO recebe
somente sua URL de banco. Essa exceção expira com a sessão e não é prática de
produção.

Administradores do EKS e URIs ECR são informados em runtime. Nenhum Account ID,
tfvars, state, kubeconfig ou conteúdo de Secret foi versionado.

## Backup e observabilidade

O módulo de backup criou o S3; a role IRSA do Velero foi desabilitada no
development acadêmico. O
bucket é globalmente único por conta/região, versionado, criptografado,
bloqueado ao público e possui lifecycle configurável. Velero não é instalado.

CloudWatch recebe log groups básicos e, quando habilitado, logs do control
plane. Prometheus, Grafana, o dashboard e as duas regras SLO foram validados no
EKS; o target do donation-service ficou `up`. OpenTelemetry/Jaeger permanece
pendente.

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
