# Development

Ambiente de demonstração da SolidaryTech. O código foi desenhado para
validação e revisão antes de qualquer provisionamento.

## Defaults do MVP

- duas zonas, duas sub-redes públicas e duas privadas;
- um único NAT Gateway, configurável e desabilitável;
- EKS 1.34 com dois nodes `t3.medium` On-Demand e endpoint privado;
- dois RDS PostgreSQL Single-AZ `db.t4g.micro`, 20 GiB e backup de 7 dias;
- DynamoDB `PAY_PER_REQUEST`, sem PITR por padrão;
- bucket Velero versionado e três log groups com retenção de 7 dias;
- logs do control plane e Spot disponíveis, mas desabilitados por padrão.

O NAT Gateway é um dos principais custos recorrentes. Se for desabilitado, os
nodes privados perdem acesso a ECR, STS e internet até a implementação de VPC
Endpoints ou outra saída controlada.

## Fluxo futuro autorizado

```text
terraform init -backend-config=backend.hcl
terraform plan -var-file=terraform.tfvars
terraform apply
```

Nesta fase somente `init -backend=false`, `fmt`, `validate`, `providers` e
`graph` são permitidos. Não copie o arquivo de exemplo sem substituir o bucket,
não armazene credenciais e não execute `plan` contra uma conta real sem nova
autorização.
