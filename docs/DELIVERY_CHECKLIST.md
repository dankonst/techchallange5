# Checklist de entrega

## Comprovado localmente

- [x] Três microsserviços construídos e executados como non-root.
- [x] Docker Compose com PostgreSQL, DynamoDB Local e LocalStack/SQS.
- [x] Cluster kind `solidarytech-local` preservado.
- [x] ArgoCD, Prometheus, Grafana e smoke test locais.

## Comprovado na AWS

- [x] Terraform development aplicado sem destroy e convergente em `No changes`.
- [x] EKS 1.34 e managed node group `ACTIVE`.
- [x] Dois nodes `Ready` nas sub-redes públicas acadêmicas.
- [x] Três ECR com imagens `aws-8988747`.
- [x] Dois RDS PostgreSQL privados e `available`.
- [x] SQS principal, DLQ e redrive policy.
- [x] DynamoDB `ACTIVE` em `PAY_PER_REQUEST`.
- [x] Bucket S3 privado, NAT Gateway e CloudWatch.
- [x] Tags FinOps aplicadas.
- [x] ArgoCD `Synced`, `Healthy` e operação `Succeeded`.
- [x] Três Deployments `Available` e Pods `Running`.
- [x] Secrets runtime criados fora do Git, sem conteúdo registrado.
- [x] CRUD dos três serviços, dois RDS, evento SQS e leitura DynamoDB.
- [x] Prometheus coletando Donation, Grafana saudável e dashboard provisionado.
- [x] SLO 99%, P95 abaixo de 500 ms e error budget de 1% definidos.

## Código e automação

- [x] Production preserva IRSA e nodes privados.
- [x] Workflow com Python, Go, build, Trivy, Kustomize e Terraform.
- [x] Estratégia FinOps, ITSM, PCN, RTO, RPO e DR documentada.
- [x] Relatório final em Markdown/PDF e roteiro preparados.
- [ ] Executar e registrar o workflow no GitHub.
- [ ] Implantar tracing e capturar trace de `POST /donations`.

## Não comprovado

- [ ] Velero instalado e restauração testada.
- [ ] Failover ativo-passivo real.
- [ ] Região secundária provisionada.
- [ ] SLA de produção medido.
- [ ] Remoção da access entry acadêmica antiga em janela autorizada.

O bucket S3 existe, mas não equivale a Velero ou restore. O PCN, RTO e RPO são
documentos/metas; não equivalem a um teste real de failover.

## Antes da submissão

- [x] Preservar o print histórico do bloqueio AWS Academy.
- [x] Registrar evidências AWS sanitizadas em `09-aws-deployment`.
- [x] Confirmar ausência de credenciais, tfvars, state, planos e kubeconfig.
- [x] Manter kind, EKS, ArgoCD, Prometheus e Grafana ligados.
- [ ] Gravar o vídeo seguindo `docs/video/ROTEIRO.md`.
- [ ] Capturar telas reais de ArgoCD e Grafana durante a gravação.
