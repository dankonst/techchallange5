# DynamoDB

Cria a tabela usada pelo `volunteer-service` em modo `PAY_PER_REQUEST`, com
criptografia e PITR configurável. O contrato atual grava e consulta
`volunteer_id` como chave simples do tipo string; por isso não são criados
sort keys ou GSIs sem necessidade comprovada.

A consulta por `ngo_id` ainda usa `Scan` no código da aplicação. Um GSI só
deverá ser adicionado após medição ou mudança explícita do contrato.
