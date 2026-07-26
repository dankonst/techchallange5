# Bootstrap do backend Terraform

Este diretório prepara somente o bucket S3 usado pelo backend remoto. O bucket
tem versionamento, criptografia, bloqueio público, TLS obrigatório e
`prevent_destroy`. O locking usa o lockfile nativo do backend S3, disponível
na versão mínima de Terraform adotada, evitando uma tabela DynamoDB exclusiva.

O bootstrap não foi executado.

## Fluxo correto, sujeito a autorização

1. Copiar `terraform.tfvars.example` para um arquivo não versionado e substituir
   o nome do bucket por um valor globalmente único e não pessoal.
2. Executar `terraform init` e revisar `terraform plan`.
3. Aplicar o bootstrap somente com autorização explícita.
4. Ler `backend_configuration` nos outputs.
5. Criar `backend.hcl` não versionado para cada ambiente.
6. Executar `terraform init -backend-config=backend.hcl`.
7. Migrar qualquer estado existente somente após backup, revisão e autorização.

O bootstrap começa com estado local porque o backend remoto ainda não existe.
Não armazene credenciais, outputs sensíveis ou arquivos de state no Git.
