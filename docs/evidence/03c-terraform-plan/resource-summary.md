# Resumo do plano de development

Comando:

`terraform plan -var-file="terraform.tfvars" -out="development.tfplan"`

Resultado: **70 to add, 0 to change, 0 to destroy**.

Doze data sources adicionais serão lidos durante o apply e não entram no total
de recursos criados.

## Recursos por grupo

| Grupo | Add | Conteúdo principal |
|---|---:|---|
| Network | 18 | VPC, 4 subnets, Internet Gateway, 1 NAT/EIP, rotas e associações |
| EKS | 5 | cluster 1.34, node group, launch template e acesso administrativo |
| ECR | 6 | 3 repositórios e 3 lifecycle policies |
| RDS | 3 | subnet group e 2 instâncias PostgreSQL 16.9 |
| SQS | 5 | fila, DLQ, policies TLS e redrive |
| DynamoDB | 1 | tabela de voluntários |
| IAM | 15 | roles/policies dedicadas, attachments e OIDC provider |
| Backup | 7 | bucket Velero, versionamento, criptografia, lifecycle e bloqueios |
| Observability | 3 | log groups dos serviços |
| Security/KMS | 7 | KMS, security groups e regras |
| **Total** | **70** | |

IAM e Security/KMS foram classificados separadamente dos módulos de origem para
que cada recurso apareça em um único grupo.

## Controles confirmados no plano

- dois RDS com `publicly_accessible = false`;
- PostgreSQL acessível por referência ao Security Group dos workloads EKS,
  sem ingresso `0.0.0.0/0`;
- endpoint EKS público e privado ativos, com exatamente um CIDR administrativo
  IPv4 `/32`;
- bucket S3 com bloqueio público completo, ownership control, versionamento e
  criptografia;
- três ECR imutáveis, com scan on push e lifecycle;
- DynamoDB em `PAY_PER_REQUEST`;
- SQS com criptografia gerenciada e policy que exige transporte seguro;
- tags `Project`, `Environment`, `CostCenter`, `ManagedBy`, `Owner` e
  `Workload` presentes nos recursos compatíveis;
- valores de certificado e secrets continuam marcados como sensitive.

O arquivo binário `development.tfplan` permanece local e ignorado. A evidência
`development-plan.txt` foi gerada com `terraform show -no-color` e sanitizada.
