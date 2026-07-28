# Incidente: indisponibilidade da AWS Academy

Data: 2026-07-27

Status: resolvido; contingência local preservada

## Sintoma

O laboratório da AWS Academy permaneceu indisponível por mais de uma hora com
a mensagem:

> account is still in cleanup

Não foi possível iniciar a conta do laboratório dentro da janela da entrega.

## Impacto durante o bloqueio

- o `terraform apply` não pode ser executado;
- naquele momento, EKS, RDS, ECR, VPC e os demais recursos AWS não foram
  provisionados;
- não há ambiente AWS disponível para validar workloads ou GitOps;
- o Terraform existente e o plano 70/0/0 permanecem preservados como evidência
  da arquitetura proposta.

## Decisão de contingência

Executamos a demonstração em Kubernetes local sobre Docker Desktop e
priorizamos:

1. manifests Kustomize e dependências locais;
2. sincronização pelo ArgoCD;
3. smoke tests dos três microsserviços;
4. Prometheus, Grafana e práticas de SRE;
5. tracing somente após o caminho principal funcionar.

O ambiente local validou workloads, configuração, GitOps e operação durante a
indisponibilidade.

## Retomada

Quando o laboratório voltou, o Terraform criou os recursos que não dependiam
de novas roles e parou em `iam:CreateRole`. O state e os recursos foram
preservados. Reutilizamos roles acadêmicas com trust para EKS/EC2, desabilitamos
OIDC/IRSA somente em development e executamos um novo plano com
`5 add / 0 change / 0 destroy`.

O EKS, node group, imagens ECR, ArgoCD, workloads, smoke tests e observabilidade
foram validados. Os detalhes sanitizados estão em
`docs/evidence/09-aws-deployment/`.

No relatório final distinguimos:

- funcionalidades comprovadas localmente;
- arquitetura AWS comprovada por código e `terraform plan`;
- recursos AWS efetivamente provisionados após a retomada;
- itens ainda pendentes, como tracing, Velero/restore e failover.

## Evidências

A captura real da mensagem está em
`docs/evidence/00-aws-academy-blocker/aws-cleanup-blocker.png`. Preservamos a
imagem sem edição.

Durante o bloqueio daquele Lab, nenhum recurso AWS foi provisionado. Um novo
Lab foi disponibilizado posteriormente e a implantação AWS descrita na seção
de retomada foi concluída.
