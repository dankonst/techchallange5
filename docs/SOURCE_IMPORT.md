# Importação do código-fonte oficial

## Proveniência

| Campo | Valor |
|---|---|
| Repositório oficial | `https://github.com/dougls/hackathon-DCLT.git` |
| Branch importada | `main` |
| Commit importado | `79f5c20de1f039ae9c43c3ef4c09ad89362f5f1a` |
| Data do commit de origem | `2026-05-22T13:35:28-03:00` |
| Data e hora da importação | `2026-07-24T20:55:35-03:00` |
| Estratégia de obtenção | Clone temporário com profundidade 1 e sem tags |

Somente os diretórios dos três microsserviços foram importados. O `.git`, o
README da raiz, workflows e quaisquer configurações externas aos diretórios
autorizados não foram incorporados ao monorepo SolidaryTech.

## Mapeamento de origem para destino

| Origem | Destino |
|---|---|
| `hackathon-DCLT/ngo-service/` | `applications/ngo-service/src/` |
| `hackathon-DCLT/donation-service/` | `applications/donation-service/src/` |
| `hackathon-DCLT/volunteer-service/` | `applications/volunteer-service/src/` |

A separação entre `src` e `tests` do monorepo foi preservada. Os testes
fornecidos futuramente pelo projeto serão mantidos fora do código de aplicação,
em `applications/<serviço>/tests/`.

## Arquivos importados

### ngo-service

| Arquivo | SHA-256 |
|---|---|
| `applications/ngo-service/src/app.py` | `94c713a93d9ee5c6e9d15ad103d3c1b0d6aad4dba232b27b7102f540ae2ddbcf` |
| `applications/ngo-service/src/requirements.txt` | `241f4fd16588a90554440ef5fd22565701fedf9ba80c0bc2e6e000289ea40419` |
| `applications/ngo-service/src/db/init.sql` | `f9f5c0fadfd059d11b9d3f51798d058f753ad866994fcd90d0dae9db11f75d92` |

### donation-service

| Arquivo | SHA-256 |
|---|---|
| `applications/donation-service/src/go.mod` | `5f671e60be01065c75702e41859e68176b923b307d8df3698112045baf3619a2` |
| `applications/donation-service/src/main.go` | `b56ba47d663f65409fe19b2a224f7ea348192b3935a79d3edb90754750b68a10` |
| `applications/donation-service/src/db/init.sql` | `dd2efea40ef9f272df23d31b623a0fec4b9c04411d0b84fb27b5ef37a92e0ae8` |

### volunteer-service

| Arquivo | SHA-256 |
|---|---|
| `applications/volunteer-service/src/app.py` | `de8e5136a921e03fd7b61277723d49d95524036e0be0ac0c1d7805811159d5f9` |
| `applications/volunteer-service/src/requirements.txt` | `2353d84a1b7fb58938732d077c95823e25e914935b7829c6eb2c4c9a7c5f996c` |

## Integridade da importação

O conteúdo, os nomes e a estrutura interna dos oito arquivos foram importados
sem alteração. A validação comparou a lista de caminhos e o SHA-256 de cada
arquivo no destino com o clone temporário da origem.

Nenhuma correção funcional foi realizada durante a importação. Modificações
futuras no código-base serão feitas em mudanças separadas e permanecerão
registradas no histórico Git do SolidaryTech.

## Adaptações posteriores à importação

A Fase 2 realizou mudanças mínimas e rastreáveis para permitir build e execução
local. Os hashes acima continuam representando exatamente o checkpoint de
importação. As alterações posteriores estão descritas em
`docs/APPLICATION_ANALYSIS.md` e incluem correções de dependência, remoção de
imports Go sem uso e suporte opcional a endpoints AWS locais.

## Como atualizar a origem futuramente

1. Crie uma branch de trabalho no SolidaryTech e confirme que o diretório de
   trabalho está limpo.
2. Faça um novo clone temporário do repositório oficial, sem copiar seu `.git`
   para este monorepo.
3. Registre a branch, o hash completo e a data do novo commit de origem.
4. Compare cada diretório oficial com o respectivo
   `applications/<serviço>/src/`.
5. Revise as diferenças contra as alterações locais já existentes; não
   sobrescreva o diretório de destino em bloco.
6. Aplique somente as mudanças aprovadas, execute as validações cabíveis e
   atualize este documento.
7. Registre a atualização em um commit próprio, preservando a rastreabilidade
   entre a origem e as adaptações locais.
