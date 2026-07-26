# EKS

Cria um cluster EKS com criptografia KMS de secrets, logs configuráveis,
endpoint privado por padrão, OIDC para IRSA e node group gerenciado em
sub-redes privadas. Não usa Fargate e não instala aplicações no cluster.

O node group usa IMDSv2 obrigatório, volumes criptografados e um security group
próprio para autorizar somente os acessos necessários a dados. Spot é opcional.
Administradores devem ser informados explicitamente por ARN e são configurados
pela EKS Access API; o criador do cluster não recebe administração implícita.

O módulo apenas exporta os comandos de kubeconfig. Ele não executa AWS CLI,
`kubectl`, Helm, ArgoCD, Prometheus ou Velero.
