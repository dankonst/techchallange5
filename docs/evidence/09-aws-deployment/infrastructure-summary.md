# Infraestrutura AWS — resumo sanitizado

Data da validação: 2026-07-28
Região: `us-east-1`
Ambiente: `development`

## Continuidade do state

O primeiro apply preservou os recursos criados antes do bloqueio de
`iam:CreateRole`. Nenhum `destroy`, bootstrap de backend ou apply de production
foi executado.

Após configurar as roles acadêmicas, desabilitar OIDC/IRSA no development e
usar sub-redes públicas somente no node group, o plano auditado foi:

```text
Plan: 5 to add, 0 to change, 0 to destroy.
Alterações IAM/OIDC: 0
```

O apply desse plano concluiu com:

```text
Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
```

Uma access entry antiga de outra conta acadêmica impediu a autenticação inicial
do caller atual. Como a exclusão de recursos estava proibida, ela foi
preservada e uma entry correta foi adicionada por outro plano auditado:

```text
Plan: 2 to add, 0 to change, 0 to destroy.
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

O plan pós-apply retornou:

```text
No changes. Your infrastructure matches the configuration.
```

## Estado observado

| Componente | Resultado |
|---|---|
| EKS | `ACTIVE`, Kubernetes 1.34 |
| Managed node group | `ACTIVE`, desired 2, duas sub-redes públicas |
| Nodes | 2 `Ready` |
| ECR | 3 repositórios, 3 imagens com tag `aws-8988747` |
| RDS PostgreSQL | 2 instâncias `available`, 0 públicas |
| SQS | fila principal, DLQ e redrive policy presentes |
| DynamoDB | `ACTIVE`, `PAY_PER_REQUEST` |
| S3 de backup | criado, privado e acessível ao caller |
| NAT Gateway | 1 `available` |
| CloudWatch | 3 log groups dos serviços |
| Tags FinOps | 39 recursos retornados com Project, Environment, CostCenter e ManagedBy |

Os RDS permaneceram nas sub-redes privadas. As sub-redes públicas atribuem IP
público automaticamente aos nodes, exceção exclusiva do AWS Academy para
evitar `NodeCreationFailure`; production continua com nodes privados.
