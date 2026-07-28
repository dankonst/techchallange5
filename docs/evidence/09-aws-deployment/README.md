# Evidências sanitizadas do deployment AWS

Esta pasta consolida a execução real de development no AWS Academy em
2026-07-27/28. Os registros omitem Account ID, IP administrativo, endpoints,
credenciais temporárias, senhas RDS e conteúdo de Secrets Kubernetes.

Arquivos:

- `infrastructure-summary.md`: planos, applies e estado dos serviços AWS;
- `iam-academy-exception.md`: roles reutilizadas e exceção sem IRSA;
- `gitops-summary.md`: imagens ECR, ArgoCD, Deployments e Secrets referenciados;
- `observability-summary.md`: Prometheus, Grafana, dashboard, SLI e SLO;
- `smoke-test-20260728-002152.txt`: fluxo funcional final no EKS e leituras
  diretas de SQS/DynamoDB.

As evidências textuais são resumos dos comandos observados no terminal. Nenhum
arquivo binário de plano, state, `terraform.tfvars`, kubeconfig ou Secret foi
copiado para esta pasta.
