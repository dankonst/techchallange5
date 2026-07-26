# Production

Configuração documental com a mesma interface de development e defaults mais
resilientes:

- três zonas e um NAT Gateway por zona;
- três nodes `t3.large` On-Demand, escaláveis até seis;
- AMI `AL2023_x86_64_STANDARD`, endpoint privado e endpoint público desligado;
- RDS Multi-AZ `db.t4g.small`, 50 GiB, backup de 30 dias, Performance Insights,
  snapshot final e proteção contra exclusão;
- DynamoDB com PITR e proteção contra exclusão;
- logs do control plane e aplicação com retenção de 30 dias;
- versões antigas de backup mantidas por 90 dias.

Os três ECR têm nomes globais na conta e são compartilhados entre ambientes;
por isso `manage_ecr_repositories` fica falso aqui e development é o owner
Terraform padrão.

Production rejeita ARNs de roles preexistentes e mantém roles dedicadas. O
backend S3 continua apenas documentado e não deve ser inicializado na Fase
3B-1.

Production não foi aplicada. Capacidade, versão do Kubernetes, região,
Multi-AZ, retenções, RTO/RPO e custos precisam de validação financeira,
aprovação executiva e revisão de segurança antes de qualquer `plan` ou `apply`.
