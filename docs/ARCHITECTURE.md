# Arquitetura

## Visão geral

A SolidaryTech conectará ONGs, doadores e voluntários por meio de três
microsserviços independentes. Este documento descreve somente a arquitetura
planejada; nenhum componente de aplicação ou nuvem foi implementado nesta
etapa.

## Domínios de aplicação

- `ngo-service`: cadastro e gestão de ONGs parceiras.
- `donation-service`: processamento de doações e Hot Path da plataforma.
- `volunteer-service`: cadastro de voluntários e associação com campanhas.

## Arquitetura planejada

Os serviços serão empacotados em contêineres, armazenados no Amazon ECR e
executados em Kubernetes gerenciado pelo Amazon EKS. O provisionamento da AWS
será feito por Terraform e o estado desejado das aplicações será entregue por
GitOps com ArgoCD.

O Amazon RDS PostgreSQL atenderá aos dados relacionais. Eventos do fluxo de
doações serão desacoplados pelo Amazon SQS. Dados do domínio de voluntários
serão armazenados no Amazon DynamoDB. Os limites e contratos entre esses
componentes serão refinados após a análise dos microsserviços.

Prometheus, Grafana e OpenTelemetry formarão a base de observabilidade. O
`donation-service` receberá prioridade em SLIs, SLOs, Golden Metrics, alertas e
testes de resiliência. Velero e Amazon S3 apoiarão backup e recuperação dos
recursos Kubernetes.

## Fluxo de entrega planejado

1. O código versionado dispara validações no GitHub Actions.
2. Testes, lint e análise de vulnerabilidades com Trivy protegem o build.
3. Imagens aprovadas são publicadas no Amazon ECR.
4. A configuração GitOps registra a versão desejada.
5. O ArgoCD sincroniza o estado desejado com o Amazon EKS.
6. A telemetria confirma saúde, desempenho e confiabilidade da entrega.

## Restrições atuais

- O código-fonte oficial foi importado sem alteração funcional, mas ainda não
  foi executado ou validado em runtime neste monorepo.
- Não há dependências instaladas.
- Não há imagens de contêiner produzidas.
- Não há infraestrutura aplicada ou recursos criados em nuvem.
- Os contratos e riscos identificados por análise estática estão registrados em
  `docs/APPLICATION_ANALYSIS.md` e ainda dependem de validação na Fase 2.
