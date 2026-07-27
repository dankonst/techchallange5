# Preflight autenticado da AWS Academy

Data: 2026-07-26

Região: `us-east-1`

## Identidade sanitizada

| Campo | Resultado |
|---|---|
| AWS CLI | `2.32.34` |
| Profile | `default` |
| STS | sucesso |
| Account | `5679...5142` |
| Principal | `arn:aws:sts::[ACCOUNT_REDACTED]:assumed-role/voclabs/[SESSION_REDACTED]` |
| Tipo | assumed role |
| Role assumida | `voclabs` |
| Session token | presente; valor não registrado |

Nenhuma access key, secret key ou session token foi copiada para o projeto.

## Consultas somente leitura

| Área | Resultado |
|---|---|
| `LabRole` | encontrada; trust e policies anexadas consultadas |
| EKS | Kubernetes 1.34 em `STANDARD_SUPPORT`, plataforma padrão `eks.29` |
| Add-ons EKS | 51 add-ons compatíveis retornados para 1.34 |
| AMI EKS | parâmetro público AL2023 x86_64 standard encontrado no SSM |
| Availability Zones | 6 disponíveis |
| `t3.medium` | disponível em 5 AZs |
| `t3.large` | disponível em 5 AZs |
| PostgreSQL 16.3 | indisponível |
| PostgreSQL 16.9 | menor 16.x disponível na consulta |
| `db.t4g.micro` com 16.9 | 4 opções ordenáveis em 5 AZs |

As AZs selecionadas pelo Terraform, `us-east-1a` e `us-east-1b`, oferecem
`t3.medium`, `t3.large` e a combinação RDS selecionada.

## Quotas retornadas

| Serviço | Quota | Valor |
|---|---|---:|
| VPC | VPCs por região | 5 |
| VPC | NAT Gateways por AZ | 5 |
| EC2 | Elastic IPs EC2-VPC | 5 |
| EC2 | instâncias Standard On-Demand | 256 |
| EKS | clusters | 100 |
| RDS | DB instances | 40 |
| RDS | armazenamento total | 100000 |

Os valores suportam o desenho do plano, mas não comprovam `iam:CreateRole` ou
`iam:PassRole`.

## IP administrativo

Um serviço público simples retornou exatamente um IPv4 público. O endereço foi
normalizado como `/32` e gravado somente no `terraform.tfvars` ignorado. O valor
não aparece nesta evidência nem no plano textual sanitizado.

## Alteração de compatibilidade

PostgreSQL 16.3 retornou `InvalidParameterCombination` e não é oferecido em
`us-east-1`. Development passou a usar PostgreSQL 16.9, a menor versão 16.x
retornada e confirmada como ordenável com `db.t4g.micro`.

Nenhum comando AWS mutável, bootstrap, `apply`, `destroy`, `kubectl` ou Helm foi
executado.
