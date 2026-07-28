# GitOps no EKS — resumo sanitizado

## Imagens

As três imagens foram construídas para `linux/amd64`, publicadas nos três
repositórios ECR e validadas por digest:

| Serviço | Tag |
|---|---|
| `ngo-service` | `aws-8988747` |
| `donation-service` | `aws-8988747` |
| `volunteer-service` | `aws-8988747` |

Os URIs ECR, que contêm Account ID, são consultados em runtime e colocados na
configuração Kustomize da Application; não fazem parte do Git.

## ArgoCD

- versão: 3.4.2;
- Application: `solidarytech-aws`;
- repositório: `https://github.com/dankonst/techchallange5.git`;
- path: `gitops/overlays/development`;
- sync: automatizado;
- prune: habilitado;
- self-heal: habilitado;
- resultado observado: `Synced`, `Healthy`, `Succeeded`.

Os três Deployments ficaram `Available`, os Pods `Running` e sem restarts no
momento da validação. Os Jobs `ngo-database-init` e
`donation-database-init` concluíram e aplicaram os schemas já existentes no
projeto aos dois RDS.

Referências de Secrets observadas, sem conteúdo:

```text
donation-service: solidarytech-aws-academy-runtime, solidarytech-database-secrets
ngo-service: solidarytech-database-secrets
volunteer-service: solidarytech-aws-academy-runtime
```

Checkpoints Git enviados para `origin/main`:

- `73e57b7` — Terraform acadêmico, overlay inicial e bootstraps;
- `3ef6998` — Jobs declarativos para os schemas RDS;
- `b4144bc` — overlay development e dois Secrets compartilhados.
