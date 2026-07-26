# Networking

Cria a VPC, duas ou mais sub-redes públicas e privadas, Internet Gateway,
tabelas de rotas e, opcionalmente, um único NAT Gateway.

As sub-redes recebem as tags de descoberta exigidas pelo EKS e por futuros
load balancers. Quando `enable_nat_gateway = false`, as sub-redes privadas não
possuem rota padrão para a internet. Nesse modo, nodes privados não conseguem
baixar imagens ou acessar APIs públicas até que VPC Endpoints, proxy ou outra
estratégia de saída seja implementada.

O NAT Gateway é deliberadamente único por padrão para o MVP. Isso reduz custo,
mas também cria dependência de uma zona. `nat_gateway_per_az` permite o desenho
mais resiliente de produção, com o custo adicional documentado.
