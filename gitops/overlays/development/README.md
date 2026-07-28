# Overlay development — AWS Academy

Este overlay reutiliza a base dos três microsserviços e contém somente valores
não sensíveis. As imagens recebem a tag imutável registrada no ECR, mas os URIs
com Account ID são injetados na `Application` em runtime por
`scripts/bootstrap-aws-argocd-application.ps1`.

Os Secrets dos workloads também não fazem parte do Git. No ambiente acadêmico,
`scripts/bootstrap-aws-academy-secrets.ps1` consulta os outputs do Terraform e
as credenciais dos bancos gerenciadas pelo RDS. O script cria:

- `solidarytech-database-secrets`, usado para mapear as duas conexões RDS;
- `solidarytech-aws-academy-runtime`, injetado apenas em Donation e Volunteer.

Essa exceção é exclusiva do AWS Academy. O desenho de produção mantém nodes
privados e autenticação dos workloads por IRSA, sem access keys em Pods.
