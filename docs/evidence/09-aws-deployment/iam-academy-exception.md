# Exceção IAM do AWS Academy

O caller acadêmico não possuía `iam:CreateRole` nem
`iam:CreateOpenIDConnectProvider`. Nenhuma role existente foi modificada e
nenhuma policy foi anexada manualmente.

## Roles reutilizadas

| Uso | Role sanitizada | Trust observada |
|---|---|---|
| EKS control plane | `arn:aws:iam::<AWS_ACCOUNT_ID>:role/c215758a5449510l15997589t1w474672-LabEksClusterRole-ejPunjXHdVDD` | `eks.amazonaws.com` |
| Managed node group | `arn:aws:iam::<AWS_ACCOUNT_ID>:role/c215758a5449510l15997589t1w474672849-LabEksNodeRole-T82gRg0lgM1I` | `ec2.amazonaws.com` |

O caller possuía `iam:PassRole` para ambas. O plano final não continha criação
ou modificação de `aws_iam_role`, attachments ou provider OIDC.

## Workloads sem IRSA

As roles acadêmicas não possuíam trust OIDC e não concediam aos Pods acesso
direto a SQS, DynamoDB ou Secrets Manager. No development acadêmico:

- OIDC e roles IRSA dos três workloads foram desabilitados;
- a role IRSA do Velero foi desabilitada, preservando o bucket S3;
- `solidarytech-database-secrets` contém somente as duas URLs RDS;
- `solidarytech-aws-academy-runtime` contém credenciais temporárias e os nomes
  das dependências AWS;
- o Secret runtime é referenciado somente por Donation e Volunteer;
- NGO recebe somente sua conexão de banco.

Nenhum valor foi versionado ou impresso. O bootstrap usa `terraform output`,
consulta os Secrets RDS em runtime e remove os manifests temporários em
`finally`.

> Exceção temporária para AWS Academy. Em produção, utilizar IRSA.

As credenciais expiram com a sessão do laboratório; sua renovação exige
reexecutar somente `scripts/bootstrap-aws-academy-secrets.ps1` e reiniciar os
workloads dependentes.

## Pendência de segurança

Uma access entry `voclabs` de uma conta acadêmica anterior foi mantida porque a
execução proibia excluir recursos. Ela não corresponde ao caller atual e deve
ser removida em uma janela futura explicitamente autorizada.
