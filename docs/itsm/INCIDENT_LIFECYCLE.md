# Ciclo de vida de incidentes

## Fluxo

Definimos o seguinte ciclo operacional:

```text
evento → detecção → correlação → registro → classificação → resposta
       → recuperação → validação → encerramento → revisão
```

## Classificação

| Prioridade | Exemplo | Resposta inicial alvo |
|---|---|---:|
| P0 | doações indisponíveis, perda/corrupção de dados ou falha regional | 15 min |
| P1 | erros/latência acima do SLO sem indisponibilidade total | 30 min |
| P2 | degradação de NGO/Volunteer ou falha sem impacto imediato | 4 h |
| P3 | alerta informativo, dívida técnica ou melhoria | próximo ciclo |

## Registro mínimo

- identificador, início, responsável e prioridade;
- serviços/usuários afetados;
- sinais e consultas que detectaram o problema;
- mudança recente e hipótese;
- decisões e ações com timestamp;
- momento da recuperação e evidência de validação;
- causa, fatores contribuintes e ações preventivas.

## Correlação operacional

Para o `donation-service`, correlacionamos:

- taxa HTTP e status;
- P95;
- falhas PostgreSQL/SQS;
- CPU, memória, restarts e readiness;
- deploy/sync do ArgoCD;
- backlog/DLQ quando disponível;
- trace somente depois de tracing implantado.

O dashboard e as regras atuais suportam detecção. Ainda não implementamos
AIOps preditivo, correlação automática ou abertura automática de tickets.

## Resposta

O Incident Commander define a prioridade e a frequência de comunicação.
Mantemos as mudanças de mitigação pequenas, reversíveis e registradas no Git.
Após a correção, repetimos health, CRUD e evento SQS, observamos o SLO e só
então encerramos o incidente.

## Post-incident review

Para P0/P1, planejamos uma revisão sem culpabilização em até cinco dias úteis:
timeline, impacto, detecção, causa, pontos positivos, lacunas e ações com
responsável e prazo. Atualizamos runbooks, alertas, testes e PCN quando
necessário.
