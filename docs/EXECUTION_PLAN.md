# Plano de execução

A contingência local foi concluída quando o AWS Academy permaneceu em
`account is still in cleanup`. Depois da retomada, preservamos o state, os
recursos e o kind; adaptamos apenas development às restrições IAM acadêmicas e
concluímos a execução na AWS.

| Fase | Resultado verificável | Status |
|---|---|---|
| 0 — Estrutura | Repositório e governança inicial. | Concluída |
| 1 — Aplicações | Três microsserviços importados e analisados. | Concluída |
| 2 — Docker | Builds, healthchecks, persistência e fluxo SQS locais. | Concluída |
| 3 — Terraform | Plan inicial 70/0/0; state preservado; plano acadêmico 5/0/0; apply e `No changes`. | Concluída em development |
| 4 — Kubernetes | kind preservado; EKS 1.34 `ACTIVE`; node group `ACTIVE`; 2 nodes `Ready`. | Concluída |
| 5 — Imagens e GitOps | 3 ECR, tag `aws-8988747`, ArgoCD `Synced/Healthy/Succeeded`. | Concluída no EKS |
| 6 — Testes | CRUD dos três domínios, dois RDS, SQS e DynamoDB reais. | Concluída no EKS |
| 7 — Observabilidade/SRE | Prometheus, Grafana, target `up`, dashboard e duas regras SLO. | Concluída no EKS |
| 8 — Tracing | Collector/Jaeger e trace distribuído não instalados. | Pendente declarada |
| 9 — CI/CD/DevSecOps | Workflow com testes, vet, build, Trivy, Kustomize e Terraform. | Estático validado; execução GitHub pendente |
| 10 — FinOps/ITSM | Tags aplicadas e documentos de custo/incidente preparados. | Concluída |
| 11 — DR | S3 criado; estratégia, RTO/RPO e procedimento documentados. | Velero/failover pendentes |
| 12 — Relatório/vídeo | Relatório, PDF, checklists e roteiro atualizados. | Vídeo pendente |

## Exceções acadêmicas ativas

- roles existentes para control plane e nodes;
- ausência de OIDC/IRSA em development;
- nodes em sub-redes públicas; RDS continua privado;
- credenciais temporárias em Secret Kubernetes somente para Donation/Volunteer;
- backend e state locais, não versionados.

Production mantém IRSA e nodes privados.

## Próximas etapas

1. Gravar o vídeo mostrando EKS, ArgoCD, smoke, Prometheus e Grafana.
2. Executar o workflow no GitHub e guardar a execução.
3. Renovar os Secrets runtime quando a sessão AWS Academy expirar.
4. Remover a access entry acadêmica antiga apenas em janela autorizada.
5. Implantar e testar tracing, Velero/restore e failover.
6. Encerrar os recursos AWS em uma operação futura explicitamente autorizada;
   nenhum `terraform destroy` foi executado nesta entrega.
