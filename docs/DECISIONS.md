# Decisões arquiteturais iniciais

Registramos as decisões que orientaram o MVP. Vamos revisá-las sempre que
surgirem novas evidências e atualizar este documento junto com a arquitetura.

| ID | Decisão | Justificativa inicial | Status |
|---|---|---|---|
| D01 | AWS como nuvem principal | Alinha os serviços gerenciados previstos e concentra a operação do MVP. | Aceita |
| D02 | Amazon EKS como Kubernetes gerenciado | Oferece integração com o ecossistema AWS e mantém Kubernetes como plataforma de execução. | Aceita |
| D03 | Terraform como infraestrutura como código | Permite provisionamento reproduzível, revisável e sem criação manual pelo console. | Aceita |
| D04 | GitHub Actions para integração contínua | Centraliza testes, segurança, build e publicação junto ao repositório. | Aceita |
| D05 | ArgoCD para GitOps | Mantém o deploy final declarativo, auditável e reconciliado a partir do Git. | Aceita |
| D06 | Amazon RDS PostgreSQL para dados relacionais | Fornece persistência relacional gerenciada aos domínios que exigirem consistência e relações. | Aceita |
| D07 | Amazon SQS para eventos de doação | Desacopla o processamento de eventos do Hot Path e ajuda a absorver variações de carga. | Aceita |
| D08 | Amazon DynamoDB para voluntários | Oferece armazenamento gerenciado e escalável para o domínio de voluntários. | Aceita |
| D09 | Prometheus, Grafana e OpenTelemetry para observabilidade | Cobre métricas, visualização e instrumentação padronizada de telemetria. | Aceita |
| D10 | Velero e Amazon S3 para backup do Kubernetes | Permite proteger e restaurar recursos e dados de backup do cluster. | Aceita |
| D11 | `donation-service` como foco de SRE | O processamento de doações é o Hot Path e tem maior impacto no objetivo da plataforma. | Aceita |
| D12 | Código oficial em `applications/<serviço>/src` | Mantém a separação `src/tests` do monorepo e preserva o código oficial integralmente; nenhuma alteração funcional foi feita durante a importação. | Aceita |
| D13 | Dois PostgreSQL locais independentes | Isola os schemas de ONG e doação e aproxima a execução local da separação de responsabilidades planejada. | Aceita |
| D14 | DynamoDB Local para voluntários | Permite validar persistência e contratos sem acessar uma conta AWS real. | Aceita |
| D15 | LocalStack somente para SQS | Limita a emulação ao serviço necessário pelo Hot Path e evita complexidade local sem benefício. | Aceita |
| D16 | Imagens-base versionadas | Python 3.11.9 slim, Go 1.21.13 Alpine, Alpine 3.20.3, PostgreSQL 16.3 Alpine, DynamoDB Local 2.5.2 e LocalStack 3.8.1 evitam tags `latest`. | Aceita |
| D17 | Correções mínimas de dependências | Pin de Werkzeug 2.2.3, remoção do módulo pgx inválido, geração de `go.sum` e remoção de imports Go não usados foram necessários para builds reproduzíveis. | Aceita |
| D18 | Endpoints AWS locais opcionais | Variáveis opcionais permitem LocalStack/DynamoDB Local; sem elas, os SDKs continuam usando endpoints padrão da AWS. | Aceita |
| D19 | Aplicações como usuário não root | As três imagens executam como `solidary`, UID/GID 10001, reduzindo privilégios no runtime. | Aceita |
| D20 | Ambientes Terraform com módulos próprios | Development e production usam os mesmos nove módulos pequenos e a mesma interface, mantendo defaults específicos no root de cada ambiente. | Aceita |
| D21 | Tags FinOps via `default_tags` | As seis tags obrigatórias são aplicadas globalmente pelo provider e complementadas apenas por tags específicas de descoberta/nome. | Aceita |
| D22 | Saída privada configurável | Development usa um NAT Gateway por padrão; production usa um por AZ. Desabilitar NAT exige endpoints ou outra saída antes de executar EKS. | Aceita |
| D23 | ECR compartilhado entre ambientes | Os três nomes exigidos são únicos na conta e pertencem ao state de development, evitando ownership duplicado. | Aceita |
| D24 | EKS privado com OIDC/IRSA | Endpoint privado é padrão, secrets usam KMS, acesso administrativo é explícito e workloads não recebem access keys. | Aceita |
| D25 | RDS com Secrets Manager gerenciado | Cada domínio possui instância privada; o RDS gera a senha e expõe somente o ARN do secret. | Aceita |
| D26 | DynamoDB sem GSI especulativo | O contrato atual exige somente `volunteer_id`; a busca por ONG permanece Scan até existir evidência para outro índice. | Aceita |
| D27 | Backup preparado, não instalado | Terraform cria bucket S3 e role IRSA do Velero, mas a instalação e os testes ficam para a fase de DR. | Aceita |
| D28 | Backend S3 com lockfile nativo | O bootstrap usa versionamento, criptografia, bloqueio público e locking do S3 do Terraform moderno, sem tabela exclusiva de locks. | Aceita |
| D29 | Production apenas documental | Defaults são mais resilientes, porém dependem de aprovação financeira/executiva e não serão aplicados nesta fase. | Aceita |
| D30 | Backend local em development na AWS Academy | Evita dependência de lock S3/bootstrap e preserva capacidade de destroy com credenciais temporárias, exigindo guarda disciplinada do state local. | Aceita |
| D31 | Endpoint EKS híbrido em development | Endpoint privado e público ficam habilitados; o público exige `admin_cidrs` IPv4 `/32` e rejeita acesso irrestrito. | Aceita |
| D32 | AL2023 explícito no node group | Kubernetes 1.34 usa `AL2023_x86_64_STANDARD`, compatível com as instâncias T3 x86_64 e sem dependência de Amazon Linux 2. | Aceita |
| D33 | Reutilização opcional de roles existentes | ARNs preexistentes podem evitar CreateRole bloqueado, mas não são alterados nem selecionados automaticamente e reduzem isolamento. | Aceita |
| D34 | RDS desligável por domínio | NGO e Donation permanecem separados, porém cada instância pode ser desabilitada se uma quota acadêmica exigir. | Aceita |
| D35 | Preflight online fail-safe | Token inválido encerra consultas AWS subsequentes; resultados regionais e da LabRole permanecem pendentes em vez de serem presumidos. | Aceita |
| D36 | PostgreSQL 16.9 no RDS de development | PostgreSQL 16.3 não é oferecido em `us-east-1`; 16.9 é a menor versão 16.x retornada e foi confirmada com `db.t4g.micro`. A imagem Docker local 16.3 permanece independente. | Aceita |
| D37 | Roles dedicadas no primeiro plano autenticado | A trust da LabRole aceita EKS e EC2, mas policies customizadas e permissões do executor não são legíveis. Reutilização permanece hipótese até um bloqueio real e análise específica. | Substituída por D46 |
| D38 | Chaves estáticas em `for_each` com valores pós-apply | Regras RDS usam um mapa com chave estática e Security Group EKS como valor, permitindo planejar dependências ainda desconhecidas sem `-target`. | Aceita |
| D39 | Contingência local por indisponibilidade do AWS Academy | Após mais de uma hora em `account is still in cleanup`, o prazo exige interromper dependências de nuvem sem alterar o Terraform ou alegar provisionamento. | Aceita |
| D40 | kind como Kubernetes de contingência | Docker Desktop não expunha Kubernetes e kind foi o primeiro ambiente disponível após a ordem de detecção definida. O cluster dedicado evita o contexto EKS anterior. | Aceita |
| D41 | Overlay local e deploy final pelo ArgoCD | Kustomize separa valores locais fictícios e dependências emuladas; o ArgoCD permanece responsável pelos Deployments dos microsserviços. | Aceita |
| D42 | Métricas Prometheus mínimas no Hot Path | Instrumentar requisições, status, duração, erros, doações e falhas PostgreSQL/SQS fornece sinais objetivos para SLOs no prazo do MVP. | Aceita |
| D43 | Tracing adiado sem evidência simulada | ArgoCD, smoke tests, Prometheus, Grafana e relatório têm prioridade. A configuração do Collector fica preservada, mas trace só será declarado após implantação e teste reais. | Aceita |
| D44 | DR ativo-passivo documental | `us-east-1` é primária e um root/state isolado poderá reutilizar os módulos em região secundária configurável. Replicação e failover permanecem lacunas explícitas. | Aceita |
| D45 | CI de contingência sem ECR | O workflow testa, valida, constrói e executa Trivy nas imagens locais, sem login ou publicação em registry AWS. | Aceita |
| D46 | Roles acadêmicas reutilizadas no EKS | O bloqueio real de `iam:CreateRole` foi contornado com roles existentes cuja trust e PassRole foram comprovadas; elas não são modificadas. | Aceita para development Academy |
| D47 | Sem OIDC/IRSA no AWS Academy | `iam:CreateOpenIDConnectProvider` é negado. Credenciais temporárias ficam em Secret runtime somente para Donation/Volunteer; production preserva IRSA. | Exceção temporária |
| D48 | Nodes públicos somente no development Academy | Duas sub-redes públicas com IP automático evitam NodeCreationFailure; control plane/RDS continuam privados e production mantém nodes privados. | Exceção temporária |
| D49 | URIs ECR injetados na Application | Account ID não entra no Git; o bootstrap consulta os três ECR e configura overrides Kustomize no objeto ArgoCD. | Aceita |
| D50 | Schemas RDS por Jobs GitOps | Jobs declarativos executam os schemas SQL existentes antes dos Deployments e usam URLs obtidas de Secret, sem credenciais no manifest. | Aceita |
| D51 | Access entry antiga preservada | A proibição de excluir recursos impediu remover uma entry de conta acadêmica anterior; ela permanece pendente de janela autorizada. | Risco aceito temporariamente |

## Governança

Antes de alterarmos uma decisão aceita, registraremos a motivação, as
alternativas, o impacto no prazo e as evidências que sustentam a mudança.
O provisionamento de development foi autorizado e concluído. Mudanças futuras,
production, bootstrap, exclusões e destroy continuam sujeitos a revisão e
autorização explícita.
