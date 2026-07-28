# Overlay AWS Academy

Este overlay reutiliza a base dos três microsserviços e contém somente valores
não sensíveis. As imagens recebem a tag imutável registrada no ECR, mas os URIs
com Account ID são injetados na `Application` em runtime por
`scripts/bootstrap-aws-argocd-application.ps1`.

Os Secrets dos workloads também não fazem parte do Git. No ambiente acadêmico,
`scripts/bootstrap-aws-academy-secrets.ps1` consulta as credenciais dos bancos
gerenciadas pelo RDS e cria os Secrets Kubernetes a partir das credenciais
temporárias presentes no processo local.

Essa exceção é exclusiva do AWS Academy. O desenho de produção mantém nodes
privados e autenticação dos workloads por IRSA, sem access keys em Pods.
