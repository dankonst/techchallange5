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

## AWS Academy e backend

Durante o Hackathon, development usa estado local para evitar bloqueios de
lock S3 e permitir um futuro destroy mesmo quando o bootstrap não puder ser
aplicado. O bloco S3 foi removido somente da configuração ativa de
development. Bootstrap, `backend.hcl.example` e o backend remoto recomendado
para production continuam preservados.

O state local nunca deve ser versionado. O mesmo diretório e os mesmos arquivos
de state precisam ser preservados até o destroy autorizado e concluído.

`terraform.tfvars`, `*.auto.tfvars`, `.terraform/`, states e planos são
ignorados. O arquivo real de development deve conter somente valores não
secretos, como o CIDR administrativo; credenciais AWS nunca pertencem a
tfvars.

## Validação sem provisionamento

Com autorização para baixar providers, execute separadamente:

```text
terraform -chdir=bootstrap init -backend=false
terraform -chdir=bootstrap validate
terraform -chdir=environments/development init -reconfigure
terraform -chdir=environments/development validate
terraform -chdir=environments/production validate
terraform fmt -recursive -check
```

O init de development seleciona o backend local implícito e não solicita
bucket. Bootstrap e production podem ser validados com os providers já
baixados, sem inicializar backend remoto.

Em ambientes acadêmicos, ARNs de roles preexistentes podem ser informados para
EKS, nodes, workloads e Velero. Essa opção não altera a role existente e só
deve ser usada após validar trust policies, permissions e `iam:PassRole`.
Production mantém roles dedicadas por padrão.

Não execute `plan` contra uma conta real, `apply`, `destroy`,
`aws eks update-kubeconfig`, `kubectl` ou Helm nesta fase.

Consulte `docs/aws-academy/AWS_ACADEMY_PREFLIGHT.md` antes de renovar
credenciais ou iniciar o primeiro plan.

## Recursos que não aceitam tags

Alguns objetos auxiliares não possuem suporte a tags próprias: rotas,
associações de route tables, regras individuais de security group, anexos de
políticas IAM, políticas de lifecycle do ECR, redrive policies do SQS e
documentos de política calculados. Seus recursos pais recebem as tags
obrigatórias.
