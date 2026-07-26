# Development

Ambiente de demonstração da SolidaryTech. O código foi desenhado para
validação e revisão antes de qualquer provisionamento.

## Defaults do MVP

- duas zonas, duas sub-redes públicas e duas privadas;
- um único NAT Gateway, configurável e desabilitável;
- EKS 1.34 com dois nodes `t3.medium` On-Demand;
- AMI gerenciada `AL2023_x86_64_STANDARD`;
- endpoint privado e endpoint público restrito por `admin_cidrs` `/32`;
- dois RDS PostgreSQL Single-AZ `db.t4g.micro`, 20 GiB e backup de 7 dias;
- DynamoDB `PAY_PER_REQUEST`, sem PITR por padrão;
- bucket Velero versionado e três log groups com retenção de 7 dias;
- logs do control plane e Spot disponíveis, mas desabilitados por padrão.

O NAT Gateway é um dos principais custos recorrentes. Se for desabilitado, os
nodes privados perdem acesso a ECR, STS e internet até a implementação de VPC
Endpoints ou outra saída controlada.

## Backend local e variáveis

Development usa backend local implícito durante a AWS Academy. O bootstrap S3
não é aplicado. Preserve o mesmo diretório e o state até o futuro destroy;
states continuam ignorados e nunca devem entrar no Git.

Copie `terraform.tfvars.example` somente depois de validar uma sessão AWS:

```text
terraform.tfvars
admin_cidrs = ["IP_PUBLICO_REAL/32"]
```

`203.0.113.10/32` é apenas um exemplo reservado e não concede acesso real.
Credenciais AWS nunca devem ser incluídas em tfvars.

Os bancos podem ser controlados por `enable_ngo_rds` e
`enable_donation_rds`. Roles preexistentes são uma exceção opcional para
limitações da Academy; valores nulos/vazios mantêm roles dedicadas.

## Fluxo futuro sujeito a autorização

```text
terraform init -reconfigure
terraform plan -var-file=terraform.tfvars
terraform apply
```

Nesta fase somente `init -reconfigure`, `fmt` e `validate` são permitidos.
Não execute `plan` contra uma conta real sem renovar credenciais, concluir o
preflight e receber nova autorização.
