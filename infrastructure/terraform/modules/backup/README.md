# Backup

Cria o bucket S3 futuro do Velero com nome composto por projeto, ambiente,
conta e região, sem dados pessoais. O bucket possui versionamento, criptografia
SSE-S3, bloqueio público, negação de transporte sem TLS e lifecycle para
versões antigas.

A role IRSA permite somente operações no bucket e as ações EC2 necessárias a
snapshots de volumes. Ações `Describe*` permanecem com recurso `*` porque essas
APIs não oferecem escopo por ARN. O módulo não instala nem executa Velero.

`existing_velero_role_arn` permite reutilizar uma role previamente preparada
sem modificá-la. O valor nulo mantém a role IRSA dedicada como padrão.
