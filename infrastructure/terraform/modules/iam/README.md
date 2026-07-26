# IAM

Prepara roles IRSA separadas para cada workload:

- `donation-service`: envia mensagens somente à fila SQS de doações e lê
  somente seu secret de banco;
- `ngo-service`: lê somente seu secret de banco;
- `volunteer-service`: executa apenas `DescribeTable`, `PutItem` e `Scan` na
  tabela de voluntários.

As trust policies restringem a identidade OIDC ao namespace e à service
account exatos. Nenhuma role administrativa é compartilhada e nenhuma access
key estática é criada. As anotações das service accounts serão adicionadas na
fase Kubernetes.

`existing_role_arns` permite apontar uma role preexistente por workload em
laboratórios que bloqueiam `iam:CreateRole`. O módulo não altera essas roles;
trust OIDC e permissões precisam ser verificadas previamente. Reutilizar uma
única LabRole reduz o isolamento e não é o default de production.
