# Matriz IAM da Fase 3B-1

| Role | Uso | Trust | Policies | CreateRole | PassRole | Exceção configurável |
|---|---|---|---|---|---|---|
| EKS cluster | control plane | EKS service | EKS Cluster Policy | sim | sim | `existing_eks_cluster_role_arn` |
| EKS nodes | managed node group | EC2 service | Worker, CNI, ECR read | sim | sim | `existing_eks_node_role_arn` |
| Donation | Pod IRSA | OIDC/SA Donation | SQS e secret | sim | não no IRSA | mapa `donation` |
| NGO | Pod IRSA | OIDC/SA NGO | secret | sim | não no IRSA | mapa `ngo` |
| Volunteer | Pod IRSA | OIDC/SA Volunteer | DynamoDB | sim | não no IRSA | mapa `volunteer` |
| Velero | Pod IRSA | OIDC/SA Velero | S3 e snapshots | sim | não no IRSA | `existing_velero_role_arn` |

Mapa de workloads: `existing_workload_role_arns`.

Quando um ARN existente é informado, Terraform não cria nem altera a role.
LabRole não foi selecionada ou validada porque a sessão AWS estava inválida.
Reutilizar uma role compartilhada reduz isolamento e é proibido por default em
production.
