# Análise técnica dos microsserviços

Esta análise partiu dos oito arquivos importados do commit oficial
`79f5c20de1f039ae9c43c3ef4c09ad89362f5f1a` e foi atualizada com os resultados
da Fase 2. Dependências, builds, healthchecks, smoke tests, integrações locais e
persistência foram validados em containers. As adaptações mínimas estão
registradas ao final deste documento.

## Matriz consolidada

| Serviço | Tecnologia | Porta | Persistência | Integração AWS | Health check | Testes | Principais riscos |
|---|---|---:|---|---|---|---|---|
| `ngo-service` | Python 3.11, Flask 2.2.2 | 8081 | PostgreSQL | Nenhuma direta | `GET /health`, apenas processo | Smoke e compilação Python passaram; sem testes unitários | Probe não verifica banco; seed SQL não é idempotente |
| `donation-service` | Go 1.21, `net/http` | 8082 | PostgreSQL | SQS com endpoint opcional | `/health`, responde 200 sem validar método ou dependências | `go test`, `go vet` e smoke passaram; sem arquivos unitários | Sem idempotência; evento SQS ainda é best effort; servidor sem timeouts |
| `volunteer-service` | Python 3.11, Flask 2.2.2 | 8083 | DynamoDB | DynamoDB com endpoint opcional | `GET /health`, apenas processo | Smoke e compilação Python passaram; sem testes unitários | `Scan` não escalável; conversão de entrada pode escapar do tratamento |

## ngo-service

### Identificação e execução

| Item | Análise |
|---|---|
| Objetivo | Cadastrar e listar ONGs parceiras. |
| Linguagem | Python; a origem declara Python 3.9 ou superior. |
| Framework | Flask 2.2.2. |
| Porta padrão | `8081`, substituível por `PORT`. |
| Arquivo de entrada | `applications/ngo-service/src/app.py`; objeto WSGI `app`. |
| Comando informado | `gunicorn --bind 0.0.0.0:8081 app:app`, a partir do diretório `src`. |
| Banco de dados | PostgreSQL, tabela `ngos`. |
| Integração AWS | Nenhuma integração direta no código. O PostgreSQL poderá ser hospedado no Amazon RDS. |

### Dependências

- `Flask==2.2.2`
- `Werkzeug==2.2.3`
- `psycopg2-binary==2.9.5`
- `gunicorn==20.1.0`
- `python-dotenv==0.21.0`

Werkzeug 2.2.3 foi fixado após a validação demonstrar que a resolução para
3.1.8 tornava Flask 2.2.2 inutilizável. Ainda não há hashes de integridade nem
lockfile transitivo.

### Variáveis de ambiente

| Variável | Obrigatória | Padrão | Uso |
|---|---|---|---|
| `DATABASE_URL` | Sim | Nenhum | DSN do PostgreSQL; a ausência encerra o processo. |
| `PORT` | Não | `8081` | Porta HTTP. |

O `python-dotenv` carrega um `.env` local quando presente. Nenhum `.env` foi
importado.

### Endpoints e contratos

| Método | Endpoint | Request | Response principal | Erros explícitos |
|---|---|---|---|---|
| GET | `/health` | Sem body | `200 {"status":"ok","service":"ngo-service"}` | Nenhum |
| POST | `/ngos` | JSON com `name`, `email`, `cause`, `city` | `201` com a linha inserida, incluindo dados gerados pelo banco | `400` campos ausentes; `409` e-mail duplicado; `500` erro interno |
| GET | `/ngos` | Sem body | `200` com array de ONGs em ordem decrescente de `id` | `500` erro interno |

O código valida somente a presença das quatro chaves do POST. Não valida tipos,
formato de e-mail, tamanho, strings vazias ou conteúdo adicional.

### Health check, erros e logs

- O health check confirma apenas que o processo Flask responde; não consulta o
  pool PostgreSQL e não serve como readiness real.
- A ausência de `DATABASE_URL` ou uma falha ao criar o pool encerra o processo.
- O POST trata conflito de unicidade separadamente, reverte a transação em
  erros e devolve mensagens genéricas ao cliente.
- A obtenção de uma conexão do pool ocorre antes do bloco `try`; uma falha ou
  esgotamento do pool pode escapar do tratamento da rota.
- Os logs usam texto com data, nível e mensagem. Não há JSON, request ID,
  trace ID, latência ou contexto padronizado.

### Testes e SQL

Não há testes. `db/init.sql` cria a tabela `ngos` e insere duas ONGs de exemplo.
O `CREATE TABLE` é idempotente, mas os `INSERT` não usam tratamento de conflito;
executar o script novamente pode falhar pela unicidade de `email`.

### Riscos e execução local

- PostgreSQL e schema precisam existir antes do processo; não há migração
  automatizada nem retry de inicialização.
- O pool é fixo entre 1 e 10 conexões e não é configurável.
- Não há timeout explícito de consultas.
- A imagem local executa Gunicorn validado como UID/GID 10001 e aguarda o
  healthcheck do PostgreSQL no Compose.
- Kubernetes ainda exigirá probes com semântica de prontidão, limites,
  graceful shutdown e política de conexão com o RDS.

## donation-service

### Identificação e execução

| Item | Análise |
|---|---|
| Objetivo | Persistir doações aprovadas e, opcionalmente, publicar um evento no SQS. É o Hot Path. |
| Linguagem | Go 1.21, conforme `go.mod` e documentação da origem. |
| Framework | Biblioteca padrão `net/http`; não há framework web externo. |
| Porta padrão | `8082`, substituível por `PORT`. |
| Arquivo de entrada | `applications/donation-service/src/main.go`, função `main`. |
| Comando informado | `go run .`, a partir do diretório `src`. |
| Banco de dados | PostgreSQL, tabela `donations`, acessada por `database/sql` e pgx. |
| Integração AWS | Amazon SQS via AWS SDK for Go v1, habilitado somente quando URL e região estão preenchidas. |

### Dependências

Dependências diretas declaradas:

- `github.com/aws/aws-sdk-go v1.51.10`
- `github.com/jackc/pgx/v4 v4.18.3`
- `github.com/joho/godotenv v1.5.1`

O container Go 1.21 confirmou que
`github.com/jackc/pgx/v4/stdlib v4.18.3` era uma declaração de módulo inválida.
A linha foi removida, `go mod tidy` adicionou `jmespath` como dependência
indireta e gerou `go.sum`. `go mod verify`, `go test ./...` e `go vet ./...`
passaram.

### Variáveis de ambiente

| Variável | Obrigatória | Padrão | Uso |
|---|---|---|---|
| `DATABASE_URL` | Sim | Nenhum | DSN do PostgreSQL; a ausência encerra o processo. |
| `PORT` | Não | `8082` | Porta HTTP. |
| `AWS_SQS_URL` | Não | Vazio | URL da fila. A integração só é ativada com região e URL. |
| `AWS_REGION` | Não | Vazio | Região da sessão SQS. A integração só é ativada com região e URL. |
| `AWS_SQS_ENDPOINT_URL` | Não | Endpoint AWS padrão | Sobrescreve o endpoint somente quando definido, permitindo LocalStack. |

O `godotenv` tenta carregar `.env`, mas ignora o erro quando ele não existe.
Credenciais não são lidas nominalmente no código; o AWS SDK utiliza sua cadeia
padrão de credenciais. Nenhuma credencial foi importada.

### Endpoints e contratos

| Método | Endpoint | Request | Response principal | Erros explícitos |
|---|---|---|---|---|
| Qualquer método | `/health` | Ignorado | `200 {"status":"ok","service":"donation-service"}` | Nenhum |
| POST | `/donations` | JSON; campos úteis: `ngo_id` numérico, `amount` numérico e `donor_name` texto | `201` com `id`, `ngo_id`, `amount`, `donor_name`, `status:"APPROVED"` e `created_at` | `400` JSON inválido; `500` falha ao inserir |
| GET | `/donations` | Sem body | `200` com array de doações em ordem decrescente de `id` | `500` falha ao consultar |
| Outros | `/donations` | Qualquer | `405 {"error":"Método não permitido"}` | `405` |

O decoder aceita chaves adicionais e não valida campos obrigatórios, valores
zero, valores negativos ou limites. O status enviado pelo cliente é ignorado e
substituído por `APPROVED`. Respostas de erro usam `http.Error`; apesar do
header definido antes, o formato efetivo e o newline acrescentado diferem das
respostas produzidas pelo encoder JSON.

### Health check, erros e logs

- O health check não testa PostgreSQL nem SQS e aceita qualquer método HTTP.
- A expressão de conexão chama `db.Ping`, mas pode registrar um erro `nil`
  quando somente o ping falhar, dificultando o diagnóstico.
- Falhas de leitura por linha, `rows.Err`, `json.Marshal` e criação da sessão
  AWS não são verificadas integralmente.
- A publicação no SQS ocorre em uma goroutine, após o commit no banco. O
  request retorna sucesso sem aguardar entrega; falhas são apenas registradas.
- Os logs usam o logger padrão em texto, sem estrutura, correlação, métricas ou
  traces.
- O servidor usa `http.ListenAndServe` sem timeouts de leitura, escrita,
  cabeçalho ou idle e sem shutdown gracioso.

### Testes e SQL

Não há testes. `db/init.sql` cria a tabela `donations`, sem seed. Não há foreign
key para ONG, restrição para valor positivo, enum/check de status ou chave de
idempotência.

### Riscos e execução local

- A inconsistência do módulo e os imports não utilizados foram corrigidos
  porque impediam a compilação; o comportamento HTTP não foi alterado.
- O PostgreSQL precisa estar disponível na inicialização; não há retry,
  backoff, migração ou degradação controlada.
- O SQS é opcional silenciosamente: configuração incompleta desativa eventos
  sem falhar o readiness.
- A combinação “commit no banco + goroutine SQS” permite doação persistida sem
  evento; não há outbox, DLQ, retry explícito ou reconciliação.
- Repetir um POST pode criar cobranças/doações duplicadas; não há chave nem
  contrato de idempotência.
- Para Docker/Kubernetes serão necessários build multi-stage, imagem mínima e
  não root, configuração segura, IAM por workload, timeouts, graceful
  shutdown, probes dependentes do objetivo, limites, estratégia de migração e
  mecanismo confiável de publicação de eventos.

## volunteer-service

### Identificação e execução

| Item | Análise |
|---|---|
| Objetivo | Cadastrar voluntários e listar inscrições associadas a uma ONG. |
| Linguagem | Python; a origem declara Python 3.9 ou superior. |
| Framework | Flask 2.2.2. |
| Porta padrão | `8083`, substituível por `PORT`. |
| Arquivo de entrada | `applications/volunteer-service/src/app.py`; objeto WSGI `app`. |
| Comando informado | `gunicorn --bind 0.0.0.0:8083 app:app`, a partir do diretório `src`. |
| Banco de dados | Amazon DynamoDB; a origem define `volunteer_id` string como partition key. |
| Integração AWS | DynamoDB obrigatório via boto3. |

### Dependências

- `Flask==2.2.2`
- `Werkzeug==2.2.3`
- `gunicorn==20.1.0`
- `python-dotenv==0.21.0`
- `boto3==1.26.50`

Werkzeug 2.2.3 foi fixado pelo mesmo erro de compatibilidade encontrado no
serviço de ONGs. Ainda não há hashes nem lockfile transitivo.

### Variáveis de ambiente

| Variável | Obrigatória | Padrão | Uso |
|---|---|---|---|
| `AWS_DYNAMODB_TABLE` | Sim | Nenhum | Nome da tabela; a ausência encerra o processo. |
| `AWS_REGION` | Não | `us-east-1` | Região do recurso DynamoDB. |
| `PORT` | Não | `8083` | Porta HTTP. |
| `AWS_DYNAMODB_ENDPOINT_URL` | Não | Endpoint AWS padrão | Sobrescreve o endpoint somente quando definido, permitindo DynamoDB Local. |

O boto3 utiliza sua cadeia padrão de credenciais, embora nomes de variáveis de
credencial não apareçam no código. O `python-dotenv` carrega `.env` quando
presente; nenhum `.env` foi importado.

### Endpoints e contratos

| Método | Endpoint | Request | Response principal | Erros explícitos |
|---|---|---|---|---|
| GET | `/health` | Sem body | `200 {"status":"ok","service":"volunteer-service"}` | Nenhum |
| POST | `/volunteers` | JSON com `name`, `email`, `ngo_id` | `201` com `volunteer_id`, `name`, `email`, `ngo_id` e `registered_at` | `400` campos ausentes; `500` falha do DynamoDB |
| GET | `/volunteers/<ngo_id>` | `ngo_id` inteiro no path | `200` com array retornado pelo DynamoDB | `500` falha de consulta ou serialização |

O POST valida apenas a presença das chaves. A conversão `int(data['ngo_id'])`
ocorre antes do bloco de tratamento de erro; valores incompatíveis podem gerar
uma exceção não tratada pela função. Não há validação de e-mail, tipos, tamanho
ou conteúdo.

### Health check, erros e logs

- O health check não consulta o DynamoDB.
- Criar `boto3.resource` e obter um objeto `Table` não confirma que a tabela
  existe ou está acessível, embora o log informe conexão.
- Operações DynamoDB são tratadas de forma genérica e retornam `500`, sem
  distinguir throttling, indisponibilidade, permissão ou entrada inválida.
- Os logs são texto com data, nível e mensagem, sem correlação, estrutura,
  métricas ou traces.

### Testes e SQL

Não há testes nem scripts SQL. Cada cadastro usa um novo UUID e grava um item
com timestamp Unix representado como string.

### Riscos e execução local

- O endpoint alternativo é opcional e foi validado com DynamoDB Local; sem a
  variável, o boto3 mantém o endpoint padrão da AWS.
- A listagem usa `Scan` com filtro por `ngo_id`; isso lê a tabela e não escala.
  A própria origem aponta a necessidade futura de um índice secundário global.
- Não há expressão condicional, unicidade de e-mail ou idempotência; retries do
  cliente criam novos UUIDs e registros duplicados.
- Não há paginação da resposta de `Scan`.
- O serviço depende de tabela, região e credenciais AWS válidas para operar,
  mas não verifica a dependência no health check.
- Para Docker/Kubernetes serão necessários imagem e execução WSGI não root,
  configuração segura, IAM por workload, probes, limites, graceful shutdown,
  paginação e modelagem DynamoDB compatível com a consulta por ONG.

## Correções implementadas na Fase 2

- Pin mínimo `Werkzeug==2.2.3` nos dois serviços Flask.
- Remoção da declaração inválida `github.com/jackc/pgx/v4/stdlib` e geração de
  `go.sum`.
- Remoção dos imports Go não utilizados `fmt` e `strconv`, que impediam build.
- Suporte opcional a `AWS_SQS_ENDPOINT_URL` e
  `AWS_DYNAMODB_ENDPOINT_URL`, sem alterar o comportamento padrão da AWS.
- Dockerfiles versionados, imagens sem tag `latest`, execução como UID/GID
  10001 e healthchecks.
- Dois PostgreSQL independentes, DynamoDB Local e LocalStack somente para SQS.
- Scripts de execução, parada e smoke; volumes são preservados por padrão.

## Lacunas para atender ao Hackathon

| Área | Evidência no código atual | Lacuna e impacto |
|---|---|---|
| Containerização | Três imagens versionadas, Go multi-stage, usuários não root e healthchecks foram validados. | Ainda faltam publicação no ECR, scan de segurança e políticas Kubernetes. |
| Health checks | Todos expõem `/health` com resposta estática. | Nenhum verifica dependências; ainda é preciso definir separadamente o que caracteriza vida e prontidão. |
| Readiness e liveness | Não existem endpoints ou semânticas separadas. | Uma única resposta 200 pode enviar tráfego a instâncias sem banco/SQS/DynamoDB utilizável. |
| Logs estruturados | Python e Go escrevem texto simples. | Faltam JSON, campos estáveis, correlação, contexto da requisição e política para dados sensíveis. |
| Métricas Prometheus | Não há instrumentação. | Faltam taxa, erros, duração, saturação e métricas de negócio, sobretudo no Hot Path. |
| Traces OpenTelemetry | Não há SDK ou propagação de contexto. | Não é possível correlacionar HTTP, PostgreSQL e AWS em traces distribuídos. |
| Tratamento de shutdown | Não há handlers de sinal ou drenagem explícita. | Pods podem encerrar requests, conexões ou publicação SQS em andamento durante rollout. |
| Testes | Smoke completo, compilação Python, `go test` e `go vet` passaram. | O código-base continua sem testes unitários; faltam contratos, carga e cenários de falha. |
| Configuração por variáveis de ambiente | Portas, persistência e endpoints AWS locais são configuráveis; `.env.example` foi validado. | Ainda faltam validação centralizada, timeouts, pool e flags operacionais. |
| Segurança | SQL usa parâmetros e não há segredo embutido. | Não há autenticação, autorização, TLS na aplicação, rate limiting, limites de body ou validação robusta de entrada. |
| Resiliência | Falhas são em geral encerramento ou resposta 500. | Não há políticas explícitas de timeout, retry/backoff, circuit breaker, degradação ou reconciliação. |
| Idempotência do `donation-service` | Cada POST executa um novo INSERT. | Repetições podem duplicar doações; faltam chave idempotente, restrição persistente e resposta reproduzível. |
| Falha no PostgreSQL | NGO e Donation dependem do banco na inicialização e retornam 500 em operações. | Não há retry de startup, timeout de consulta, readiness confiável, migração automatizada ou estratégia de recuperação. |
| Falha no SQS | Publicação é uma goroutine best effort e o erro só é logado. | Uma doação pode ser confirmada sem evento; faltam outbox, retry, DLQ, alarme e reconciliação. |
| Falha no DynamoDB | Exceções viram 500 genérico. | Faltam tratamento de throttling, timeout, retry observável, paginação e comportamento de degradação. |

## Prioridades sugeridas para a próxima fase

1. Criar testes unitários mínimos antes de novas refatorações, priorizando
   idempotência e garantia de evento do `donation-service`.
2. Modelar infraestrutura Terraform sem executar `apply` sem autorização.
3. Preparar configuração Kubernetes com readiness/liveness reais, limites e
   graceful shutdown.
4. Adicionar scans de imagem e dependência no pipeline antes da publicação.
