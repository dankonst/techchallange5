# Decisões arquiteturais iniciais

Estas decisões orientam o MVP e devem ser revistas quando surgirem evidências
novas. Qualquer mudança deve atualizar este documento e a arquitetura.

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

## Governança

Antes de alterar uma decisão aceita, registre a motivação, as alternativas, o
impacto no prazo e as evidências que sustentam a mudança. Provisionamentos
continuam sujeitos a revisão e autorização explícita.
