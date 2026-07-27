# SRE do donation-service

## Serviço crítico

Definimos o `donation-service` como Hot Path: ele recebe a intenção de doação,
grava no PostgreSQL e publica um evento SQS. Falhas nessa sequência afetam
diretamente o objetivo da plataforma.

## SLIs e SLOs

| SLI | Cálculo | SLO |
|---|---|---|
| Disponibilidade | requisições não-5xx / total, excluindo `/metrics` | 99% |
| Latência | P95 da duração HTTP | abaixo de 500 ms |
| Processamento | incremento de doações `APPROVED` | sinal operacional, sem SLO nesta fase |
| Dependências | contadores de falha PostgreSQL/SQS | zero esperado |

Para produção, recomendamos uma janela de 30 dias. Nas evidências locais usamos
cinco minutos apenas para demonstrar as consultas.

## PromQL

Disponibilidade:

```promql
sum(rate(solidarytech_donation_service_http_requests_total{
  path!="/metrics",status!~"5.."}[5m]))
/
clamp_min(sum(rate(solidarytech_donation_service_http_requests_total{
  path!="/metrics"}[5m])), 1e-9)
```

Latência P95:

```promql
histogram_quantile(
  0.95,
  sum by (le) (
    rate(solidarytech_donation_service_http_request_duration_seconds_bucket{
      path!="/metrics"}[5m])
  )
)
```

Error budget simplificado:

```text
budget mensal = 1 - 0,99 = 1%
consumo = (1 - disponibilidade observada) / 1% × 100
```

## Golden Signals

- Traffic: `solidarytech_donation_service_http_requests_total`.
- Errors: status 5xx e `application_errors_total`.
- Latency: histogram `http_request_duration_seconds`.
- Saturation: CPU/memória do container e capacidade PostgreSQL/SQS.

Métricas adicionais: `donations_processed_total`,
`postgres_failures_total` e `sqs_failures_total`.

## Alertas

Configuramos `DonationAvailabilitySLOBreach` para disparar quando a taxa 5xx
exceder 1% por cinco minutos. `DonationLatencySLOBreach` dispara quando o P95
supera 500 ms pelo mesmo período. Em produção, recomendamos alertas de burn
rate em janelas curta e longa para reduzir ruído.

## Runbook resumido

1. Confirmamos alerta, período e mudança recente.
2. Consultamos o dashboard e separamos tráfego, erro, latência e saturação.
3. Comparamos falhas PostgreSQL e SQS.
4. Verificamos Pods, readiness, restarts e endpoints do ServiceMonitor.
5. Em regressão de release, pausamos o sync automático e revertemos pelo Git.
6. Em falha PostgreSQL, preservamos os dados antes de qualquer reinício.
7. Em falha SQS, confirmamos a persistência sem duplicar transações.
8. Executamos o smoke test depois da mitigação.
9. Registramos impacto, duração, causa, recuperação e ações preventivas.

## Resultado local

O Prometheus encontrou o target `donation-service` como `up`. Na janela
registrada, observamos disponibilidade 1, P95 aproximado de 4,75 ms e consumo
de 0% do error budget. Esse resultado comprova a instrumentação local no
instante do teste, não desempenho ou confiabilidade em produção.
