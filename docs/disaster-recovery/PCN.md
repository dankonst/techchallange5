# Plano de Continuidade de Negócio

## Escopo e estado

Definimos este PCN para o caminho essencial da SolidaryTech: consultar ONGs,
registrar doações, persistir a transação e publicar seu evento. Adotamos a
estratégia **ativo-passivo**.

Tratamos este documento como plano de recuperação, não como evidência de
failover. O ambiente primário de development e o bucket S3 foram
provisionados, mas Velero, região secundária, restauração e failover não foram
executados. Portanto, não medimos os RTOs e RPOs abaixo.

## Objetivos declarados

| Nível | Escopo | RTO alvo | RPO alvo |
|---|---|---:|---:|
| P0 | Donation, PostgreSQL Donation e fila | 4 horas | 24 horas |
| P1 | NGO e PostgreSQL NGO | 8 horas | 24 horas |
| P2 | Volunteer e DynamoDB | 12 horas | 24 horas |

Os valores são conservadores porque replicação cross-region ainda não está
modelada. Com cópia contínua de backups e dados na região passiva, a equipe
poderá revisar o objetivo do Hot Path para RTO de 2 horas e RPO de 1 hora,
somente após testes.

## Papéis

| Papel | Responsabilidade |
|---|---|
| Incident Commander | Declara desastre, coordena comunicação e autoriza failover |
| Platform Lead | Provisiona/valida rede, cluster, GitOps e observabilidade |
| Data Lead | Seleciona backups, restaura dados e valida consistência |
| Application Lead | Executa smoke tests e valida o fluxo de doação |
| Communications Lead | Atualiza interessados, linha do tempo e status |

Em uma equipe pequena, uma pessoa pode acumular papéis, mas a aprovação de
failover e a execução devem ser registradas.

## Critérios de ativação

Ativaremos o PCN quando um incidente P0 indicar indisponibilidade regional ou
recuperação primária acima do RTO. Antes da decisão:

1. confirmar que a falha não é apenas de credencial, DNS ou acesso;
2. congelar mudanças e registrar o último deploy conhecido;
3. estimar o ponto de recuperação disponível;
4. avaliar risco de split-brain e bloquear escrita na região primária;
5. obter aprovação do Incident Commander.

## Sequência de recuperação

1. Declarar incidente e iniciar linha do tempo.
2. Identificar o último backup consistente e sua idade.
3. Preparar state e variáveis isoladas da região passiva.
4. Executar `terraform plan` e revisar mudanças destrutivas.
5. Obter autorização explícita antes de qualquer `apply`.
6. Levantar infraestrutura passiva conforme `WARM_STANDBY.md`.
7. Restaurar primeiro Donation PostgreSQL, depois NGO e Volunteer.
8. Sincronizar manifests pelo ArgoCD.
9. Validar SQS/DLQ, secrets, health, métricas e alertas.
10. Executar o smoke test completo, incluindo o evento da doação.
11. Alterar tráfego/DNS somente após aprovação.
12. Monitorar erros, latência, backlog e consistência por pelo menos 30 minutos.

## Failback

O retorno à região primária exige uma nova janela: congelar escrita, reconciliar
dados, obter um ponto consistente, executar plan, validar o primário e mudar o
tráfego de forma controlada. Failback não deve ser automático.

## Testes

- tabletop trimestral do incidente regional;
- validação mensal de `terraform fmt` e `terraform validate`;
- teste semestral de restauração de dados;
- teste anual de failover completo, com RTO/RPO medidos;
- revisão do PCN após cada incidente ou mudança arquitetural material.

Não executamos esses testes na AWS durante esta contingência.
