# Checklist de entrega

## Fase 0 — estrutura inicial

- [x] Repositório Git inicializado.
- [x] Estrutura de diretórios criada.
- [x] Arquivos básicos de governança criados.
- [x] Plano, arquitetura, decisões e checklists documentados.
- [x] Nenhuma aplicação fictícia, dependência ou infraestrutura criada.
- [x] Primeiro commit revisado e autorizado.

## Aplicações e execução local

- [x] Três microsserviços importados e analisados.
- [x] Requisitos e contratos documentados.
- [x] Testes dos serviços executados.
- [x] Dockerfiles e Docker Compose implementados e validados.

## Plataforma e entrega

- [x] Infraestrutura Terraform criada, formatada e validada estaticamente.
- [ ] Autorização obtida antes de qualquer `terraform apply`.
- [ ] Workloads Kubernetes validados no Amazon EKS.
- [ ] Pipeline GitHub Actions com testes, lint, build e Trivy validado.
- [ ] Imagens publicadas no Amazon ECR.
- [ ] Deploy final reconciliado pelo ArgoCD.

## Operação

- [ ] Métricas, logs e traces instrumentados.
- [ ] Dashboards e alertas testados.
- [ ] Golden Metrics, SLIs e SLOs do `donation-service` documentados.
- [ ] Custos e decisões FinOps documentados.
- [ ] Fluxo ITSM/AIOps demonstrado.
- [ ] Backup e restauração com Velero/S3 testados.

## Entrega acadêmica

- [ ] Checklist de evidências completo e com caminhos válidos.
- [ ] Relatório final revisado contra os critérios de avaliação.
- [ ] Vídeo roteirizado, gravado e revisado.
- [ ] Ausência de credenciais e segredos confirmada.
- [ ] Estado final do repositório revisado.
