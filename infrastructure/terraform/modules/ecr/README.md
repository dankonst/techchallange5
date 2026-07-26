# ECR

Cria os repositórios de imagens da plataforma com tags imutáveis, scan no
push, criptografia gerenciada pela AWS e política de ciclo de vida baseada em
quantidade. A exclusão forçada fica desabilitada por padrão.

A política de ciclo de vida do ECR não aceita tags próprias; as tags globais
são aplicadas aos repositórios pelo provider.
