# Infraestrutura AWS com Terraform

Código da infraestrutura planejada da SolidaryTech. Nenhum recurso foi criado
por esta configuração.

## Estrutura

```text
infrastructure/terraform/
├── bootstrap/
├── environments/
│   ├── development/
│   └── production/
└── modules/
    ├── backup/
    ├── dynamodb/
    ├── ecr/
    ├── eks/
    ├── iam/
    ├── networking/
    ├── observability/
    ├── rds/
    └── sqs/
```

Cada módulo possui interface pequena, outputs próprios e documentação. Tags
FinOps são aplicadas por `default_tags` nos providers dos ambientes, sem
replicar o mesmo mapa nos módulos.

## Validação sem conta AWS

Com autorização para baixar providers, execute separadamente:

```text
terraform -chdir=bootstrap init -backend=false
terraform -chdir=bootstrap validate
terraform -chdir=environments/development init -backend=false
terraform -chdir=environments/development validate
terraform -chdir=environments/production init -backend=false
terraform -chdir=environments/production validate
terraform fmt -recursive -check
```

`terraform init -backend=false` baixa providers e módulos locais, mas não
consulta credenciais nem cria recursos. Os lockfiles resultantes devem ser
versionados; `.terraform/`, states e planos permanecem ignorados.

Não execute `plan` contra uma conta real, `apply`, `destroy`,
`aws eks update-kubeconfig`, `kubectl` ou Helm nesta fase.

## Recursos que não aceitam tags

Alguns objetos auxiliares não possuem suporte a tags próprias: rotas,
associações de route tables, regras individuais de security group, anexos de
políticas IAM, políticas de lifecycle do ECR, redrive policies do SQS e
documentos de política calculados. Seus recursos pais recebem as tags
obrigatórias.
