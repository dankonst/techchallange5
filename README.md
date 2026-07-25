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

**Ambiente local conteinerizado e validado.** Os três microsserviços possuem
imagens próprias, executam como usuário não root e são orquestrados com dois
PostgreSQL independentes, DynamoDB Local e LocalStack para SQS. Builds,
healthchecks, smoke tests, publicação SQS e persistência após reinicialização
foram comprovados em `docs/evidence/02-docker/`.

Não há infraestrutura provisionada ou recursos externos em nuvem.

## Requisitos

Para a execução local são necessários:

- Git;
- Docker Engine com daemon Linux ativo;
- Docker Compose v2;
- PowerShell 5.1 ou superior para os scripts principais, ou shell compatível
  para inicialização e parada.

O ambiente foi validado com Git 2.50.1, Docker 28.2.2, Docker Compose 2.37.1 e
PowerShell 5.1. Python e Go no host não são necessários, pois dependências,
testes e builds são executados nos containers.

Nunca armazene credenciais ou segredos neste repositório.

## Execução local

Copie os valores locais de exemplo. Eles são fictícios e servem somente para o
ambiente Docker Compose:

```powershell
Copy-Item .env.example .env
```

Em Shell:

```sh
cp .env.example .env
```

Inicie o ambiente:

```powershell
.\scripts\start-local.ps1
```

Ou:

```sh
sh scripts/start-local.sh
```

Execute os smoke tests:

```powershell
.\scripts\smoke-local.ps1
```

O relatório é salvo em `docs/evidence/02-docker/`.

Visualize os logs:

```powershell
docker compose logs --follow
docker compose logs --follow donation-service
```

Pare o ambiente preservando os volumes:

```powershell
.\scripts\stop-local.ps1
```

Para um reset explícito dos dados locais:

```powershell
.\scripts\stop-local.ps1 -Volumes
```

O reset remove somente os volumes declarados no Compose. Imagens não são
removidas e nenhum `prune` é executado.

### Endpoints locais

| Componente | Endereço |
|---|---|
| NGO Service | `http://localhost:8081` |
| Donation Service | `http://localhost:8082` |
| Volunteer Service | `http://localhost:8083` |
| PostgreSQL NGO | `localhost:5433` |
| PostgreSQL Donation | `localhost:5434` |
| DynamoDB Local | `http://localhost:8000` |
| LocalStack SQS | `http://localhost:4566` |

### Solução de problemas

- **Daemon indisponível:** inicie o Docker Desktop e confirme `docker info`.
- **Arquivo `.env` ausente:** copie novamente `.env.example`; nunca versione
  `.env`.
- **Porta ocupada:** altere somente a porta do host correspondente no `.env`.
- **Container não saudável:** execute `docker compose ps` e
  `docker compose logs <serviço>`.
- **Dados locais inconsistentes:** faça o reset explícito de volumes e inicie
  novamente. Essa operação apaga os dados locais.

## Documentação

- [Plano de execução](docs/EXECUTION_PLAN.md)
- [Proveniência da importação](docs/SOURCE_IMPORT.md)
- [Análise técnica das aplicações](docs/APPLICATION_ANALYSIS.md)
- [Checklist de evidências](docs/EVIDENCE_CHECKLIST.md)
- [Arquitetura](docs/ARCHITECTURE.md)
- [Decisões iniciais](docs/DECISIONS.md)
- [Checklist de entrega](docs/DELIVERY_CHECKLIST.md)
