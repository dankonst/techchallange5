# EKS

Cria um cluster EKS com criptografia KMS de secrets, logs configuráveis,
endpoint privado por padrão, OIDC para IRSA e node group gerenciado em
sub-redes privadas. Não usa Fargate e não instala aplicações no cluster.

O node group usa IMDSv2 obrigatório, volumes criptografados e um security group
próprio para autorizar somente os acessos necessários a dados. Spot é opcional
e a AMI x86_64 é fixada em `AL2023_x86_64_STANDARD`.
Administradores devem ser informados explicitamente por ARN e são configurados
pela EKS Access API; o criador do cluster não recebe administração implícita.

`cluster_role_arn` e `node_role_arn` permitem reutilizar roles previamente
validadas em ambientes restritos. Quando nulos, o módulo cria roles dedicadas.
Roles preexistentes não são modificadas e precisam ter trust, policies e
PassRole compatíveis.

O módulo apenas exporta os comandos de kubeconfig. Ele não executa AWS CLI,
`kubectl`, Helm, ArgoCD, Prometheus ou Velero.
