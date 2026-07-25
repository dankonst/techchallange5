# SolidaryTech

A SolidaryTech é uma plataforma para conectar ONGs, doadores e voluntários.
Este repositório será desenvolvido durante o Hackathon da Fase 5 da Pós-Tech
FIAP, com o objetivo de entregar uma solução funcional, demonstrável,
documentada e operável em nuvem.

## Microsserviços importados

- `ngo-service`: cadastro e gestão de ONGs parceiras, em
  `applications/ngo-service/src/`.
- `donation-service`: processamento de doações, em
  `applications/donation-service/src/`.
- `volunteer-service`: cadastro de voluntários e associação com campanhas, em
  `applications/volunteer-service/src/`.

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

**Código-base oficial importado e analisado.** Os três microsserviços foram
copiados sem alteração funcional do repositório oficial, com origem e
integridade registradas em `docs/SOURCE_IMPORT.md`. Nenhuma dependência foi
instalada e os serviços ainda não foram executados. Não há infraestrutura
provisionada ou recursos em nuvem.

## Requisitos

O código-base declara Python 3.9 ou superior para `ngo-service` e
`volunteer-service`, e Go 1.21 para `donation-service`. PostgreSQL é uma
dependência dos serviços de ONGs e doações; DynamoDB atende voluntários e SQS é
uma integração opcional do fluxo de doações. Os requisitos detalhados e os
riscos encontrados estão em `docs/APPLICATION_ANALYSIS.md`.

Git é necessário para o versionamento. Docker, Terraform, Kubernetes e as
demais ferramentas da stack serão exigidos apenas nas fases correspondentes.

Nunca armazene credenciais ou segredos neste repositório.

## Execução local

**Pendente.** A origem informa comandos de referência, mas eles ainda não foram
validados neste monorepo. As instruções locais serão publicadas somente após a
execução controlada dos três serviços e de suas dependências na Fase 2.

## Documentação

- [Plano de execução](docs/EXECUTION_PLAN.md)
- [Proveniência da importação](docs/SOURCE_IMPORT.md)
- [Análise técnica das aplicações](docs/APPLICATION_ANALYSIS.md)
- [Checklist de evidências](docs/EVIDENCE_CHECKLIST.md)
- [Arquitetura](docs/ARCHITECTURE.md)
- [Decisões iniciais](docs/DECISIONS.md)
- [Checklist de entrega](docs/DELIVERY_CHECKLIST.md)
