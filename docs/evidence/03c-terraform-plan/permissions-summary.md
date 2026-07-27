# Análise de permissões e LabRole

## Leituras concluídas

- `iam:GetRole`, `iam:ListAttachedRolePolicies` e
  `iam:ListRolePolicies` funcionaram para `LabRole`.
- A trust policy aceita `eks.amazonaws.com`, `ec2.amazonaws.com` e a própria
  `LabRole`, além de outros serviços do laboratório.
- Há sete managed policies anexadas: três customizadas do laboratório e quatro
  AWS managed policies visíveis (`AmazonEKSClusterPolicy`,
  `AmazonEKSWorkerNodePolicy`, `AmazonEC2ContainerRegistryReadOnly` e
  `AmazonSSMManagedInstanceCore`).
- A `LabRole` não possui inline policies.

## AccessDenied documentados

| Consulta | Ação negada | Resultado |
|---|---|---|
| leitura dos documentos das três policies customizadas | `iam:GetPolicy` | `AccessDenied` nas três |
| leitura da role executora `voclabs` | `iam:GetRole` | `AccessDenied` por explicit deny |

As negações não foram contornadas e nenhuma policy ou role foi alterada.

## Conclusão de compatibilidade

| Uso | Avaliação |
|---|---|
| EKS control plane | trust adequada e `AmazonEKSClusterPolicy` visível; reutilização plausível, mas não comprovada |
| Managed node group | trust EC2 adequada e policies Worker/ECR visíveis; a policy CNI não está visível entre as AWS managed |
| Workloads IRSA | exige trust OIDC específica, que não foi observada na trust atual |
| Velero IRSA | exige trust OIDC específica, que não foi observada na trust atual |

`iam:CreateRole` e `iam:PassRole` são permissões do principal executor, não da
role que será passada ao EKS. Como a role `voclabs` e os documentos customizados
não podem ser lidos, ambas permanecem inconclusivas. A `LabRole` não foi
selecionada automaticamente.

O primeiro plano mantém roles dedicadas para cluster, nodes, workloads e
Velero. Antes de um futuro `apply`, a sessão deve permitir pelo menos as ações
IAM planejadas, incluindo criação/configuração das roles e
`iam:PassRole` para as roles de cluster e node group. Se o `apply` for negado,
a correção mínima deve partir da ação e do recurso exatos retornados, sem anexar
policies ou reutilizar a `LabRole` por suposição.
