# Plano de execução

O trabalho está dividido em fases curtas, verificáveis e orientadas às
evidências exigidas pelo hackathon. Uma fase só deve avançar depois de seus
resultados serem testados, documentados e registrados.

| Fase | Objetivo | Critério de saída | Status |
|---|---|---|---|
| Fase 0: Estrutura inicial | Criar o repositório, a árvore inicial e os documentos de governança. | Estrutura e arquivos obrigatórios validados pelo Git. | Concluída |
| Fase 1: Importação e análise dos microsserviços | Importar, inventariar e compreender dependências, contratos, dados e riscos dos três serviços. | Origem e integridade registradas; código integralmente analisado e lacunas documentadas, sem alteração funcional. | Concluída |
| Fase 2: Execução local e Docker | Executar os serviços localmente e produzir imagens e composição para desenvolvimento. | Builds, healthchecks, smoke, SQS e persistência validados com evidências. | Concluída |
| Fase 3A: Código Terraform | Modelar rede, EKS, ECR, RDS, SQS, DynamoDB, IAM, observabilidade, backup e backend. | Código formatado e validado nos dois ambientes e bootstrap, sem plan real ou apply. | Concluída |
| Fase 3B-1: Preflight AWS Academy | Adaptar backend local, endpoint, AMI, toggles e roles; validar identidade e compatibilidade sem plan. | Código validado; sessão inválida e consultas online pendentes claramente documentadas. | Concluída |
| Fase 3B-2: Primeiro plano autorizado | Renovar credenciais, concluir consultas de leitura e revisar o plano de development. | Plano salvo fora do Git e revisado; nenhum apply sem autorização separada. | Pendente |
| Fase 4: Kubernetes e GitOps | Criar manifests, bases, overlays e aplicações ArgoCD. | Estado desejado versionado e sincronização demonstrável. | Pendente |
| Fase 5: CI/CD e DevSecOps | Automatizar testes, análise, build, Trivy e publicação de imagens. | Pipelines reproduzíveis, protegidos e evidenciados. | Pendente |
| Fase 6: Observabilidade e APM | Instrumentar métricas, logs e traces e preparar dashboards e alertas. | Telemetria ponta a ponta visível e documentada. | Pendente |
| Fase 7: SRE e Golden Metrics | Definir SLIs, SLOs, alertas e práticas de resposta, priorizando o Hot Path. | Golden Metrics e objetivos do `donation-service` demonstráveis. | Pendente |
| Fase 8: FinOps | Estimar, acompanhar e otimizar custos da solução. | Custos, premissas e oportunidades registrados. | Pendente |
| Fase 9: ITSM e AIOps | Estruturar eventos, incidentes e automações assistidas por dados operacionais. | Cenário de detecção e resposta demonstrável. | Pendente |
| Fase 10: Backup e Disaster Recovery | Implementar e testar backup com Velero/S3 e recuperação de dados e workloads. | Procedimento de restauração testado, cronometrado e evidenciado. | Pendente |
| Fase 11: Relatório, evidências e vídeo | Consolidar documentos, provas e narrativa da apresentação. | Entrega revisada contra todos os critérios do hackathon. | Pendente |

## Regras de execução

- Priorizar o caminho crítico e resultados demonstráveis.
- Não provisionar recursos sem autorização explícita.
- Registrar a evidência na mesma fase em que ela for produzida.
- Atualizar arquitetura, decisões e checklists quando o desenho mudar.
- Interromper o avanço quando uma validação crítica falhar.
