# Checklist de evidências

As evidências devem ser registradas durante a execução, com nomes descritivos,
data quando relevante e contexto suficiente para serem auditáveis. Todos os
itens começam pendentes.

| ID | Requisito | Implementação planejada | Evidência necessária | Caminho da evidência | Status |
|---|---|---|---|---|---|
| E01 | Microsserviços funcionais | Importar, analisar, testar e documentar os três serviços. | Execução e testes dos serviços, incluindo o fluxo de doação. | `docs/evidence/01-applications/` | Pendente |
| E02 | Conteinerização e execução local | Criar Dockerfiles e composição local após a análise das aplicações. | Builds, healthchecks, smoke, usuários não root, SQS e persistência comprovados. | `docs/evidence/02-docker/` | Concluído |
| E03 | Infraestrutura como código | Modelar recursos AWS e preparar compatibilidade com AWS Academy. | Preflight autenticado e primeiro plano de development revisado: 70 add, 0 change, 0 destroy; nenhum apply. | `docs/evidence/03-terraform/`, `docs/evidence/03b-aws-academy/` e `docs/evidence/03c-terraform-plan/` | Fase 3B-2 concluída; não implantada |
| E04 | Kubernetes no EKS | Definir workloads, configurações, políticas e exposição dos serviços. | Recursos saudáveis, rollout e fluxo funcional no cluster. | `docs/evidence/04-kubernetes/` | Pendente |
| E05 | CI/CD e DevSecOps | Automatizar testes, lint, build, scan Trivy e publicação no ECR. | Execuções bem-sucedidas e resultados das verificações. | `docs/evidence/05-cicd/` | Pendente |
| E06 | GitOps | Gerenciar o deploy final por aplicações ArgoCD. | Sincronização, saúde e histórico das aplicações. | `docs/evidence/06-argocd/` | Pendente |
| E07 | Observabilidade e APM | Instrumentar Prometheus, Grafana, OpenTelemetry e APM. | Métricas, dashboards, alertas e traces correlacionados. | `docs/evidence/07-observability/` | Pendente |
| E08 | SRE do Hot Path | Definir Golden Metrics, SLIs, SLOs e resposta para o `donation-service`. | Consultas, objetivos, alertas e teste de comportamento. | `docs/evidence/08-sre/` | Pendente |
| E09 | FinOps | Estimar e acompanhar custos, limites e oportunidades de otimização. | Relatório de custos e decisões justificadas. | `docs/evidence/09-finops/` | Pendente |
| E10 | ITSM e AIOps | Correlacionar sinais operacionais e estruturar o fluxo de incidentes. | Cenário reproduzível de detecção, registro e resposta. | `docs/evidence/10-aiops/` | Pendente |
| E11 | Backup e Disaster Recovery | Configurar Velero/S3 e procedimentos de recuperação. | Backup, restauração, RTO/RPO observado e resultado do teste. | `docs/evidence/11-disaster-recovery/` | Pendente |
