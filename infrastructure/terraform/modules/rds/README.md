# RDS

Cria instâncias PostgreSQL isoladas para os domínios NGO e Donation. As
instâncias ficam exclusivamente em sub-redes privadas, sem IP público, e a
porta 5432 aceita somente security groups explicitamente informados.

O RDS gera e gerencia a senha mestre no AWS Secrets Manager. O Terraform
exporta apenas o ARN do secret, nunca o valor da senha. Armazenamento e backups
são criptografados, e proteção contra exclusão, Multi-AZ, retenção e
Performance Insights são configuráveis.

Development usa Single-AZ e classe pequena. Production deve usar Multi-AZ,
retenção maior e proteção contra exclusão, sujeitos a validação financeira.
