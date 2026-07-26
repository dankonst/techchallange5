# Preflight AWS Academy

Data: 2026-07-26

Região de development: `us-east-1`

Estado: preflight estático concluído; preflight autenticado pendente

Nenhum `plan`, `apply`, `destroy`, bootstrap, `kubectl`, Helm ou comando AWS
mutável foi executado.

## Identidade e credenciais

| Verificação | Resultado |
|---|---|
| AWS CLI | 2.32.34 |
| Profile explícito | não configurado |
| Região configurada | `us-east-1` |
| Credenciais em variáveis de ambiente | ausentes |
| Session token em variável de ambiente | ausente |
| Expiração informada em variável de ambiente | indisponível |
| `aws configure list` | executado com saída sensível redigida |
| `aws sts get-caller-identity` | falhou com `InvalidClientTokenId` |
| Account ID | não validado |
| Tipo de principal | não validado |
| ARN do principal | não validado |

A máquina possui uma credencial padrão inválida ou expirada fora das variáveis
de ambiente. Ela não foi exibida, alterada ou renovada. É necessário copiar um
novo conjunto temporário da AWS Academy antes do preflight online.

## Consultas de leitura

Executadas:

| Comando | Resultado |
|---|---|
| `aws --version` | sucesso |
| `aws configure list` | sucesso; valores sensíveis redigidos |
| `aws sts get-caller-identity` | `InvalidClientTokenId` |

Não executadas após a falha STS:

- leitura da `LabRole` e de suas policies;
- add-ons disponíveis do EKS 1.34;
- Availability Zones;
- ofertas de `t3.medium` e `t3.large`;
- versões e opções ordenáveis do RDS PostgreSQL;
- quotas EKS, EC2, RDS, VPC, EIP e NAT.

Isso segue o fail-safe da fase: credencial ausente ou expirada interrompe todas
as outras chamadas AWS. Não houve `AccessDenied`; houve token inválido.

## Compatibilidade estática

- Kubernetes permanece em `1.34`.
- Managed node group usa explicitamente `AL2023_x86_64_STANDARD`.
- `t3.medium` e `t3.large` são x86_64 e compatíveis com a AMI escolhida.
- A AWS documenta AL2023 para versões EKS suportadas e o valor
  `AL2023_x86_64_STANDARD` na API de managed node groups.
- A família RDS `db.t4g` é documentada para PostgreSQL e usa Graviton2/Arm.
- Disponibilidade regional/account-specific de EKS 1.34, instâncias EC2,
  `db.t4g.micro` e PostgreSQL 16.3 permanece pendente de consulta autenticada.

Referências públicas:

- <https://docs.aws.amazon.com/eks/latest/userguide/al2023.html>
- <https://docs.aws.amazon.com/eks/latest/APIReference/API_CreateNodegroup.html>
- <https://docs.aws.amazon.com/ec2/latest/instancetypes/gp.html>
- <https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.DBInstanceClass.Types.html>

## Endpoint EKS

Development:

- endpoint privado habilitado;
- endpoint público habilitado;
- `admin_cidrs` obrigatório e limitado a IPv4 `/32`;
- `0.0.0.0/0` rejeitado;
- exemplo versionado: `203.0.113.10/32`;
- IP real deve existir somente em `terraform.tfvars` ignorado pelo Git.

Production:

- endpoint privado habilitado;
- endpoint público desabilitado por padrão;
- nenhum CIDR administrativo pessoal versionado.

O IP real não foi consultado porque a identidade AWS não foi validada e não é
necessário criar `terraform.tfvars` nesta etapa.

## Backend e ciclo de vida

Development usa o backend local implícito durante o Hackathon. Não existe bloco
S3 ativo e `terraform init -reconfigure` não solicita bucket. O bootstrap e
`backend.hcl.example` permanecem documentados para adoção futura.

Regras operacionais:

1. executar futuro `plan/apply/destroy` sempre no mesmo diretório;
2. preservar `terraform.tfstate` e seu backup local até o destroy concluído;
3. nunca versionar ou apagar o state antes do destroy;
4. renovar as credenciais temporárias antes de plan/apply/destroy;
5. guardar backup seguro do state fora do Git;
6. destruir o ambiente assim que a demonstração terminar;
7. migrar para backend remoto somente com autorização e procedimento testado.

Production mantém backend S3 apenas como desenho e não deve ser inicializada,
planejada ou aplicada nesta fase.

## Matriz IAM e PassRole

| Role Terraform | Serviço | Trust esperado | Policies gerenciadas/inline | CreateRole | PassRole | Alternativa acadêmica | Risco |
|---|---|---|---|---|---|---|---|
| EKS cluster | control plane EKS | `eks.amazonaws.com` | `AmazonEKSClusterPolicy` | sim | sim, no CreateCluster | `existing_eks_cluster_role_arn` | LabRole pode não confiar no EKS |
| EKS nodes | EC2 do node group | `ec2.amazonaws.com` | WorkerNode, CNI e ECR ReadOnly | sim | sim, no CreateNodegroup | `existing_eks_node_role_arn` | policy ou PassRole podem ser insuficientes |
| Donation | Pod/IRSA | OIDC + service account Donation | SQS SendMessage e secret Donation | sim | não no fluxo IRSA | `existing_workload_role_arns["donation"]` | role compartilhada reduz isolamento |
| NGO | Pod/IRSA | OIDC + service account NGO | secret NGO | sim | não no fluxo IRSA | `existing_workload_role_arns["ngo"]` | role compartilhada reduz isolamento |
| Volunteer | Pod/IRSA | OIDC + service account Volunteer | DynamoDB mínimo | sim | não no fluxo IRSA | `existing_workload_role_arns["volunteer"]` | role compartilhada reduz isolamento |
| Velero | Pod/IRSA | OIDC + service account Velero | S3 e snapshots EC2 | sim | não no fluxo IRSA | `existing_velero_role_arn` | permissões amplas podem exceder necessidade |

Quando um ARN preexistente é informado, os módulos não criam nem alteram a
role. A trust policy e as permissions devem existir previamente.

A `LabRole` não foi consultada porque STS falhou. Ela não é selecionada por
default. Antes de reutilizá-la é obrigatório confirmar:

- mesma conta do cluster, evitando cross-account PassRole;
- trust para `eks.amazonaws.com`, `ec2.amazonaws.com` ou OIDC, conforme uso;
- policies necessárias;
- permissão do principal atual para `iam:PassRole`;
- impacto da redução de isolamento.

Production mantém valores nulos/vazios e cria roles separadas.

## RDS e NAT

Os RDS NGO e Donation continuam separados, pequenos e sem aumento de storage,
classe ou retenção. `enable_ngo_rds` e `enable_donation_rds` permitem
desabilitá-los individualmente, além do toggle global `enable_rds`.

Uma otimização futura poderá consolidar os bancos em uma instância PostgreSQL,
mantendo bancos ou schemas separados. Isso não foi implementado nesta fase.

Development mantém exatamente um NAT Gateway quando
`enable_nat_gateway = true`; `nat_gateway_per_az = false`. O NAT gera custo
enquanto existir. Desabilitá-lo pode impedir nodes privados de acessar ECR e
outros serviços sem VPC Endpoints.

## Renovação de credenciais

- [ ] Encerrar e reiniciar a sessão do laboratório quando necessário.
- [ ] Copiar as três credenciais temporárias atuais sem gravá-las no Git.
- [ ] Confirmar presença de access key, secret key e session token.
- [ ] Confirmar `aws sts get-caller-identity`.
- [ ] Verificar Account ID e principal esperado.
- [ ] Confirmar `us-east-1`.
- [ ] Executar somente as consultas de preflight pendentes.
- [ ] Verificar tempo restante antes de qualquer operação autorizada.
- [ ] Renovar novamente antes do futuro destroy.

## Riscos restantes

- confiança e policies reais da `LabRole` desconhecidas;
- `iam:CreateRole` e `iam:PassRole` não verificados;
- quotas e ofertas regionais não verificadas;
- suporte account-specific a EKS 1.34 e RDS PostgreSQL 16.3 não verificado;
- backend local exige disciplina para não perder o state;
- credenciais podem expirar durante provisionamento ou destroy;
- NAT e EKS geram custo enquanto o ambiente existir;
- o CIDR administrativo real ainda não foi obtido.
