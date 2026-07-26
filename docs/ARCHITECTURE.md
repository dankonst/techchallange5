# Arquitetura

## Visão geral

A SolidaryTech conecta ONGs, doadores e voluntários por meio de três
microsserviços independentes. A arquitetura local está implementada em Docker
Compose; a arquitetura AWS está modelada e validada estaticamente em Terraform,
mas ainda não foi provisionada.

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

O desenho detalhado, incluindo diagrama Mermaid, rede, segurança, dados, IAM,
backup, tags e diferenças entre ambientes está em
`docs/architecture/AWS_INFRASTRUCTURE.md`.

## Infraestrutura Terraform validada

Nove módulos próprios compõem os ambientes development e production:
networking, EKS, ECR, RDS, SQS, DynamoDB, IAM, observability e backup. O
bootstrap S3 permanece separado. Development usa defaults econômicos;
production possui defaults mais resilientes e permanece apenas documental.

Providers são limitados a intervalos compatíveis e seus lockfiles estão
versionados. As validações não configuraram backend remoto, não carregaram
credenciais e não criaram recursos AWS.

Para a AWS Academy, development usa backend local e deve preservar o state no
mesmo diretório até o destroy. O EKS usa `AL2023_x86_64_STANDARD`, endpoint
privado e endpoint público limitado a CIDRs administrativos `/32`. Production
continua com endpoint público desligado e backend remoto apenas documentado.

Roles dedicadas permanecem o padrão. Development aceita ARNs preexistentes
somente como exceção acadêmica, após validação de trust, policies e PassRole.

## Arquitetura local validada

Todos os componentes executam em uma rede bridge exclusiva
`solidarytech-local-network`. Somente portas necessárias são publicadas em
`127.0.0.1`.

| Aplicação | Dependência local | Inicialização |
|---|---|---|
| `ngo-service` | PostgreSQL exclusivo `ngo-db` | Aguarda banco saudável e executa o schema oficial |
| `donation-service` | PostgreSQL exclusivo `donation-db` e SQS no LocalStack | Aguarda banco saudável e criação idempotente da fila |
| `volunteer-service` | DynamoDB Local | Aguarda criação idempotente da tabela `SolidaryTechVolunteers` |

Os PostgreSQL usam volumes separados. DynamoDB Local e LocalStack também
possuem volumes nomeados. `docker compose down` preserva os dados; a remoção de
volumes exige uma opção explícita. A persistência de ONG, doação e voluntário
foi confirmada após parada e nova subida do ambiente.

Os serviços Python executam com Gunicorn. O serviço Go usa build multi-stage e
uma imagem final sem toolchain. As três aplicações executam como UID/GID 10001.
Endpoints alternativos para SQS e DynamoDB são aplicados somente quando as
variáveis locais correspondentes existem.

## Fluxo de entrega planejado

1. O código versionado dispara validações no GitHub Actions.
2. Testes, lint e análise de vulnerabilidades com Trivy protegem o build.
3. Imagens aprovadas são publicadas no Amazon ECR.
4. A configuração GitOps registra a versão desejada.
5. O ArgoCD sincroniza o estado desejado com o Amazon EKS.
6. A telemetria confirma saúde, desempenho e confiabilidade da entrega.

## Restrições atuais

- O código-fonte recebeu somente adaptações mínimas de compatibilidade local,
  registradas em `docs/APPLICATION_ANALYSIS.md`.
- Dependências, imagens, serviços e persistência foram validados localmente.
- O código Terraform foi formatado e validado; não houve `plan` real, `apply`,
  bootstrap ou recurso criado em nuvem.
- Healthchecks ainda não representam readiness completa das dependências.
- Observabilidade, segurança avançada e resiliência permanecem para fases
  posteriores.
