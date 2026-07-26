# Grafos Terraform

`bootstrap.dot` foi gerado diretamente por `terraform graph` e contém o grafo
do backend S3 planejado.

Nos roots development e production, `terraform graph` solicitou inicialização
do backend S3. O comando não foi forçado porque backend e conta AWS estão fora
do escopo autorizado da Fase 3A. O grafo consolidado e revisável dos ambientes
está no diagrama Mermaid de `docs/architecture/AWS_INFRASTRUCTURE.md`.

Nenhum `plan` artificial foi criado para produzir grafos.
