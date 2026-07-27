# Checklist de evidências

| ID | Requisito | Evidência | Estado |
|---|---|---|---|
| E00 | Bloqueio AWS Academy | `docs/incidents/AWS_ACADEMY_BLOCKER.md` e `docs/evidence/00-aws-academy-blocker/aws-cleanup-blocker.png` | Comprovado pela captura real |
| E01 | Aplicações funcionais | Smoke atual em `docs/evidence/04-kubernetes-local/smoke-tests.txt` e histórico Docker | Comprovado localmente |
| E02 | Contêineres | `docs/evidence/02-docker/` | Comprovado localmente |
| E03 | Infraestrutura como código | `docs/evidence/03-terraform/`, `03b-aws-academy/` e `03c-terraform-plan/` | Código/plan comprovados; nada provisionado |
| E04 | Kubernetes | `docs/evidence/04-kubernetes-local/` | Comprovado no kind; EKS não validado |
| E05 | CI/CD e DevSecOps | `.github/workflows/ci-local.yml` e `docs/evidence/05-cicd/local-validation.txt` | Validações locais concluídas; Trivy/execução GitHub pendentes |
| E06 | GitOps | `docs/evidence/06-argocd-local/` | ArgoCD local Synced/Healthy |
| E07 | Observabilidade | `docs/evidence/07-observability/` e dashboard JSON | Prometheus/Grafana comprovados; tracing pendente |
| E08 | SRE | `docs/evidence/08-sre/` e `docs/sre/SRE.md` | SLOs e consultas comprovados em janela local |
| E09 | FinOps | `docs/finops/FINOPS.md` e `TERRAFORM_COST_DRIVERS.md` | Análise documental; sem fatura AWS |
| E10 | ITSM/AIOps | `docs/itsm/INCIDENT_LIFECYCLE.md` | Fluxo documentado; automação AIOps não demonstrada |
| E11 | Disaster Recovery | `docs/disaster-recovery/PCN.md` e `WARM_STANDBY.md` | Estratégia documentada; failover não testado |
| E12 | Relatório, vídeo e validação final | `docs/FINAL_REPORT.md`, `docs/FINAL_REPORT.pdf`, `docs/video/ROTEIRO.md` e `docs/evidence/12-final-validation/summary.txt` | Relatório/PDF/roteiro prontos; validação local concluída; vídeo pendente |

## Critério de honestidade

Os registros textuais de comandos comprovam somente o ambiente local e o
instante indicado. O plan comprova a intenção do Terraform, não recursos na
AWS. Mantemos como pendente qualquer item sem evidência observável.
