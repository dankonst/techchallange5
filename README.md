# SolidaryTech

A SolidaryTech é uma plataforma para conectar ONGs, doadores e voluntários.
Este repositório será desenvolvido durante o Hackathon da Fase 5 da Pós-Tech
FIAP, com o objetivo de entregar uma solução funcional, demonstrável,
documentada e operável em nuvem.

## Microsserviços previstos

- `ngo-service`: cadastro e gestão de ONGs parceiras.
- `donation-service`: processamento de doações.
- `volunteer-service`: cadastro de voluntários e associação com campanhas.

> O `donation-service` é o **Hot Path** da plataforma e receberá prioridade nas
> práticas de confiabilidade, desempenho, observabilidade e recuperação.

## Stack tecnológica planejada

- Contêineres e execução local: Docker e Docker Compose
- Orquestração: Kubernetes e Amazon EKS
- Registro de imagens: Amazon ECR
- Dados: Amazon RDS PostgreSQL e Amazon DynamoDB
- Mensageria: Amazon SQS
- Infraestrutura como código: Terraform
- CI/CD e GitOps: GitHub Actions e ArgoCD
- Segurança: Trivy
- Observabilidade: Prometheus, Grafana, OpenTelemetry e APM/AIOps
- Backup e recuperação: Velero e Amazon S3

## Estado atual

**Estrutura inicial.** Nesta etapa foram criados somente o esqueleto do
repositório e os documentos básicos de governança. Não há aplicações,
dependências, infraestrutura provisionada ou recursos em nuvem.

## Requisitos

Os requisitos de runtime, versões de linguagens, ferramentas locais e
credenciais serão definidos após a importação e análise dos microsserviços.
Git será necessário para o versionamento. Docker, Terraform, Kubernetes e as
demais ferramentas da stack serão exigidos apenas nas fases correspondentes.

Nunca armazene credenciais ou segredos neste repositório.

## Execução local

**Pendente.** As instruções de execução local serão documentadas depois que os
microsserviços forem importados, analisados e preparados para execução.

## Documentação

- [Plano de execução](docs/EXECUTION_PLAN.md)
- [Checklist de evidências](docs/EVIDENCE_CHECKLIST.md)
- [Arquitetura](docs/ARCHITECTURE.md)
- [Decisões iniciais](docs/DECISIONS.md)
- [Checklist de entrega](docs/DELIVERY_CHECKLIST.md)
