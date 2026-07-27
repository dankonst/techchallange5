# Checklist de entrega

## Comprovado localmente

- [x] Três microsserviços construídos como imagens locais.
- [x] Cluster kind `solidarytech-local` com node `Ready`.
- [x] PostgreSQL NGO/Donation, DynamoDB Local e SQS LocalStack no Kubernetes.
- [x] Manifests base/overlay Kustomize com probes, recursos e non-root.
- [x] Donation com ServiceAccount e PodDisruptionBudget.
- [x] ArgoCD `Synced`, `Healthy` e operação `Succeeded`.
- [x] Health e CRUD dos três serviços.
- [x] Evento de doação recebido na fila SQS local.
- [x] Prometheus coletando o endpoint do Donation.
- [x] Grafana saudável e dashboard provisionado.
- [x] SLO 99% e P95 abaixo de 500 ms definidos com alertas.

## Código e automação

- [x] Terraform preservado e plan existente preservado.
- [x] Workflow com Python, Go, build, Trivy, Kustomize e Terraform.
- [x] Estratégia FinOps, ITSM e DR documentada.
- [x] Relatório final em Markdown/PDF e roteiro de vídeo preparados.
- [ ] Executar e registrar o workflow no GitHub.
- [ ] Implantar tracing e capturar trace de `POST /donations`.

## AWS — não executado por bloqueio

- [ ] EKS provisionado.
- [ ] RDS provisionado.
- [ ] ECR provisionado e imagens publicadas.
- [ ] SQS/DynamoDB provisionados.
- [ ] Failover ativo-passivo testado.
- [ ] Velero/S3 instalado e restauração testada.

Nenhum dos itens AWS acima pode ser marcado com base apenas no plan.

## Antes da submissão

- [x] Copiar o print real do AWS Academy para a pasta indicada.
- [x] Revisar `git diff` e confirmar ausência de credenciais.
- [x] Obter autorização antes de commit e push.
- [ ] Gravar o vídeo seguindo `docs/video/ROTEIRO.md`.
- [ ] Capturar telas reais de ArgoCD e Grafana durante a gravação.
