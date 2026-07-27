# Preflight AWS Academy

Data: 2026-07-26

Região de development: `us-east-1`

Estado: preflight autenticado concluído e primeiro plano de development validado

Nenhum `apply`, `destroy`, bootstrap, `kubectl`, Helm ou comando AWS mutável foi
executado. Recursos AWS criados, alterados ou removidos: zero.

## Identidade e credenciais

| Verificação | Resultado |
|---|---|
| AWS CLI | 2.32.34 |
| Profile | `default` |
| Região | `us-east-1` |
| `aws configure list` | sucesso; valores sensíveis não registrados |
| `aws sts get-caller-identity` | sucesso |
| Account ID | `5679...5142` |
| Principal | `arn:aws:sts::[ACCOUNT_REDACTED]:assumed-role/voclabs/[SESSION_REDACTED]` |
| Tipo | assumed role |
| Role assumida | `voclabs` |
| Session token | presente; valor não registrado |

Nenhuma credencial foi gravada em `terraform.tfvars`, evidências, documentação
ou arquivos versionados.

## Compatibilidade autenticada

- EKS 1.34 está em `STANDARD_SUPPORT`, plataforma padrão `eks.29`.
- A consulta de add-ons retornou 51 opções compatíveis com 1.34.
- O parâmetro público SSM da AMI otimizada
  `AL2023_x86_64_STANDARD` para EKS 1.34 existe.
- `t3.medium` e `t3.large` estão disponíveis em cinco AZs, incluindo
  `us-east-1a` e `us-east-1b`.
- PostgreSQL 16.3 não está disponível.
- PostgreSQL 16.9 é a menor versão 16.x retornada e está disponível com
  `db.t4g.micro` em cinco AZs.
- Development foi alterado de PostgreSQL 16.3 para 16.9.

Referências públicas:

- <https://docs.aws.amazon.com/eks/latest/userguide/al2023.html>
- <https://docs.aws.amazon.com/eks/latest/APIReference/API_CreateNodegroup.html>
- <https://docs.aws.amazon.com/ec2/latest/instancetypes/gp.html>
- <https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.DBInstanceClass.Types.html>

## Quotas

| Serviço | Quota observada | Necessidade do plano |
|---|---:|---:|
| VPCs por região | 5 | 1 |
| NAT Gateways por AZ | 5 | 1 em uma AZ |
| Elastic IPs EC2-VPC | 5 | 1 |
| instâncias EC2 Standard On-Demand | 256 | 2–3 `t3.medium` |
| clusters EKS | 100 | 1 |
| DB instances RDS | 40 | 2 |

As quotas observadas comportam o plano. Elas não substituem a validação de
permissões IAM durante um apply autorizado.

## LabRole e permissões

A trust policy da `LabRole` aceita `eks.amazonaws.com`, `ec2.amazonaws.com` e a
própria role. Policies AWS managed visíveis incluem cluster EKS, worker node,
ECR ReadOnly e SSM core. A role não possui inline policies.

AccessDenied documentados e não contornados:

- `iam:GetPolicy` nas três policies customizadas da AWS Academy;
- `iam:GetRole` na role executora `voclabs`, por explicit deny.

Consequentemente, `iam:CreateRole` e `iam:PassRole` permanecem inconclusivos.
Trust e policies visíveis tornam a `LabRole` uma possibilidade para cluster e
nodes, mas não comprovam todas as permissões. Workloads e Velero exigem trust
OIDC que não foi observada.

O primeiro plano mantém roles dedicadas. A `LabRole` não foi alterada, recebeu
zero policies novas e não foi selecionada automaticamente.

## Endpoint EKS e IP administrativo

Development:

- endpoint privado habilitado;
- endpoint público habilitado;
- exatamente um IPv4 público administrativo em `/32`;
- `0.0.0.0/0` rejeitado;
- IP real apenas no `terraform.tfvars` ignorado;
- IP removido do plano textual e das evidências.

Production continua apenas documental, com endpoint público desabilitado por
padrão, e não foi inicializada, planejada ou aplicada nesta fase.

## Backend e ciclo de vida

Development usa backend local implícito. `terraform init -reconfigure` não
solicitou bucket e nenhum `terraform.tfstate` de recursos existia antes ou
depois do plano.

Regras operacionais:

1. executar futuro `apply` e `destroy` no mesmo diretório de development;
2. preservar `terraform.tfstate` e seu backup até o destroy concluído;
3. nunca versionar state, `terraform.tfvars` ou plano binário;
4. renovar e verificar STS imediatamente antes de apply e destroy;
5. guardar backup seguro do state fora do Git;
6. destruir recursos cobrados após a demonstração;
7. não usar o backend production nem executar o bootstrap sem nova autorização.

## Primeiro plano

Comando executado:

`terraform plan -var-file="terraform.tfvars" -out="development.tfplan"`

Uma primeira tentativa encontrou um erro local de `for_each` no Security Group
do RDS. A interface foi corrigida para usar uma chave estática e o SG
desconhecido como valor. Após `fmt` e `validate`, a repetição justificada passou:

**70 to add, 0 to change, 0 to destroy**.

O plano confirma RDS privados, PostgreSQL sem ingresso aberto, EKS restrito ao
`/32`, S3 com bloqueio público, ECR com scan/lifecycle, DynamoDB
`PAY_PER_REQUEST` e tags FinOps nos recursos compatíveis.

## Riscos antes do apply

- `iam:CreateRole`, `iam:PassRole` e outras ações IAM podem ser negadas;
- a sessão temporária pode expirar durante EKS/RDS ou antes do destroy;
- EKS, dois nodes, NAT e dois RDS são os principais custos recorrentes;
- bucket S3 não vazio e ECR com imagens podem bloquear destroy;
- a chave KMS possui janela de exclusão de 30 dias;
- o backend local exige preservação disciplinada do state.

## Checklist para uma futura execução autorizada

- [x] Credenciais temporárias presentes no profile local.
- [x] `aws sts get-caller-identity` validado.
- [x] Account, principal e região conferidos.
- [x] Compatibilidade EKS, EC2 e RDS consultada.
- [x] Quotas relevantes consultadas.
- [x] Primeiro plano com zero destroy gerado e sanitizado.
- [ ] Confirmar tempo restante suficiente na AWS Academy.
- [ ] Confirmar autorização explícita para `terraform apply`.
- [ ] Confirmar permissões IAM necessárias ou aceitar o primeiro bloqueio real.
- [ ] Definir guarda do state local e janela de destroy.
- [ ] Renovar novamente as credenciais antes do destroy.
