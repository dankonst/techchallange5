# Plano de execução

Adaptamos o plano em 2026-07-27 depois que o AWS Academy permaneceu por mais de
uma hora em `account is still in cleanup`. Preservamos o Terraform e o plan
existentes, não executamos `apply`/`destroy` e demonstramos a plataforma em
Kubernetes local.

| Fase | Resultado verificável | Status |
|---|---|---|
| 0 — Estrutura | Repositório e governança inicial. | Concluída |
| 1 — Aplicações | Três microsserviços importados e analisados. | Concluída |
| 2 — Docker | Builds, healthchecks, persistência e fluxo SQS locais. | Concluída |
| 3 — Terraform | Módulos validados e plan de development `70 add / 0 change / 0 destroy`. | Concluída sem provisionamento |
| 4 — Kubernetes local | kind `solidarytech-local`, dependências, imagens e workloads saudáveis. | Concluída |
| 5 — GitOps | ArgoCD com Application `Synced` e `Healthy`. | Concluída localmente |
| 6 — Testes | Health, criação e consulta nos três domínios e publicação SQS. | Concluída localmente |
| 7 — Observabilidade/SRE | Prometheus, Grafana, ServiceMonitor, dashboard, SLOs e alertas. | Concluída localmente |
| 8 — Tracing | Configuração de Collector preservada; Collector, Jaeger e trace não implantados. | Pendente documentada |
| 9 — CI/CD/DevSecOps | Workflow com testes, vet, build, Trivy, Kustomize e Terraform. | Implementada; execução remota pendente |
| 10 — FinOps/ITSM | Custos, governança e ciclo de incidente documentados. | Concluída documentalmente |
| 11 — DR | Estratégia ativo-passivo, procedimento, RTO e RPO declarados. | Concluída documentalmente; teste pendente |
| 12 — Relatório/vídeo | Relatório final, checklists e roteiro. | Concluída; gravação pendente |

## Próximas etapas técnicas

1. Gravar a demonstração local enquanto o cluster está saudável.
2. Executar o workflow no GitHub e guardar a execução em
   `docs/evidence/05-cicd/`.
3. Quando o AWS Academy voltar, renovar credenciais, repetir o preflight e
   revisar um novo plan.
4. Executar `terraform apply` somente com autorização explícita e janela para
   validar e destruir o ambiente.
5. Implantar e testar tracing e DR sem transformar metas em evidência.

## Regras preservadas

- Nenhum recurso AWS foi provisionado nesta contingência.
- Nenhum comando AWS, `terraform apply` ou `terraform destroy` faz parte do
  plano local.
- O Terraform e suas evidências existentes devem permanecer intactos.
- O ArgoCD reconcilia o deploy das aplicações.
- Segredos do overlay local são fictícios e exclusivos da demonstração.
