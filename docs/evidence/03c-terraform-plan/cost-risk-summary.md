# Custos e riscos do plano

## Maiores direcionadores de custo

1. EKS control plane por hora.
2. Dois nodes On-Demand `t3.medium`, cada um com 40 GiB gp3.
3. Um NAT Gateway, incluindo horas e dados processados.
4. Duas instâncias RDS Single-AZ `db.t4g.micro`, com 20–50 GiB cada.
5. CloudWatch Logs, S3 de backup, ECR e transferências conforme o uso.

EKS, RDS e node group também são os recursos com maior tempo esperado de
criação. NAT e dependências de rede podem ampliar o tempo total.

## Riscos da AWS Academy

- `iam:CreateRole`, attachments, inline policies, OIDC provider e
  `iam:PassRole` não puderam ser comprovados;
- credenciais temporárias podem expirar durante EKS/RDS ou antes do destroy;
- criação do EKS e managed node group depende de PassRole;
- políticas de laboratório podem conter explicit denies não visíveis;
- serviços gerenciados podem consumir tempo relevante da sessão acadêmica.

## Nomes e remoção

- o bucket Velero inclui conta e região, mas o nome S3 ainda precisa ser
  globalmente único;
- ECR, EKS, RDS e IAM exigem nomes únicos em seus respectivos escopos;
- o bucket usa `force_destroy = false` e pode bloquear destroy se contiver
  objetos/versionamentos;
- os ECR usam `force_delete = false` e podem bloquear destroy se contiverem
  imagens;
- a chave KMS tem janela de exclusão de 30 dias;
- os RDS de development usam `deletion_protection = false` e
  `skip_final_snapshot = true`;
- ENIs do EKS, NAT, rotas e Security Groups exigem ordem correta no destroy.

## Recomendação operacional

Não executar `apply` até confirmar tempo suficiente na sessão, permissões IAM,
orçamento e um procedimento de preservação do state local. Após uma
demonstração autorizada, remover imagens e objetos que bloqueiem o destroy,
executar o destroy no mesmo diretório e confirmar que não restaram recursos
cobráveis.
