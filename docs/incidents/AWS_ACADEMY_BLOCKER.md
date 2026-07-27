# Incidente: indisponibilidade da AWS Academy

Data: 2026-07-27

Status: contingência local ativa

## Sintoma

O laboratório da AWS Academy permaneceu indisponível por mais de uma hora com
a mensagem:

> account is still in cleanup

Não foi possível iniciar a conta do laboratório dentro da janela da entrega.

## Impacto

- o `terraform apply` não pode ser executado;
- EKS, RDS, ECR, VPC e os demais recursos AWS não foram provisionados;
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

O ambiente local valida workloads, configuração, GitOps e operação, mas não
comprova provisionamento AWS. No relatório final distinguimos:

- funcionalidades comprovadas localmente;
- arquitetura AWS comprovada por código e `terraform plan`;
- recursos AWS não provisionados devido à indisponibilidade do laboratório.

## Evidências

A captura real da mensagem está em
`docs/evidence/00-aws-academy-blocker/aws-cleanup-blocker.png`. Preservamos a
imagem sem edição.

Declaração explícita: **nenhum recurso AWS foi provisionado nesta contingência**.
