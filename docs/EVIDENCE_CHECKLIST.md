# Checklist de evidências

| ID | Requisito | Evidência | Estado |
|---|---|---|---|
| E00 | Bloqueio histórico AWS Academy | `docs/incidents/AWS_ACADEMY_BLOCKER.md` e captura em `00-aws-academy-blocker/` | Comprovado |
| E01 | Aplicações funcionais | Smokes em `04-kubernetes-local/` e `09-aws-deployment/` | Comprovado localmente e no EKS |
| E02 | Contêineres | `docs/evidence/02-docker/` | Comprovado |
| E03 | Infraestrutura como código | `03-terraform/`, `03b-aws-academy/`, `03c-terraform-plan/` e `09-aws-deployment/infrastructure-summary.md` | Plan, apply e convergência comprovados |
| E04 | Kubernetes | `04-kubernetes-local/` e `09-aws-deployment/` | kind e EKS comprovados |
| E05 | CI/CD e DevSecOps | `.github/workflows/ci-local.yml` e `05-cicd/local-validation.txt` | Validação estática/local; GitHub pendente |
| E06 | GitOps | `06-argocd-local/` e `09-aws-deployment/gitops-summary.md` | ArgoCD local e EKS comprovados |
| E07 | Observabilidade | `07-observability/` e `09-aws-deployment/observability-summary.md` | Prometheus/Grafana local e EKS; tracing pendente |
| E08 | SRE | `08-sre/`, dashboard JSON e regras SLO | SLI/SLO/dashboard comprovados |
| E09 | AWS runtime | `docs/evidence/09-aws-deployment/` | EKS, RDS, ECR, SQS, DynamoDB, S3 e smoke comprovados |
| E10 | FinOps | `docs/finops/` e resumo AWS | Tags comprovadas; fatura não analisada |
| E11 | ITSM/AIOps | `docs/itsm/INCIDENT_LIFECYCLE.md` | Fluxo documentado; AIOps automático não demonstrado |
| E12 | Disaster Recovery | `docs/disaster-recovery/` | S3 criado; Velero/failover não testados |
| E13 | Relatório e vídeo | `FINAL_REPORT.md`, `FINAL_REPORT.pdf` e `video/ROTEIRO.md` | Relatório pronto; vídeo pendente |

## Critério de honestidade

As evidências AWS registram estados observados em 2026-07-28, não um SLA
contínuo. Permanecem pendentes: execução do workflow no GitHub, tracing
distribuído, Velero/restore, failover real, região secundária e remoção
autorizada da access entry acadêmica antiga.
