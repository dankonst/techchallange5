# Tracing — configuração preservada, execução pendente

O pipeline OTLP básico do Collector foi preservado em
`collector-config.yaml`, com exportação planejada para um Jaeger local.

O Collector, o Jaeger e a instrumentação do `donation-service` não foram
implantados nesta contingência. A prioridade do prazo foi assegurar Argo CD,
smoke tests, Prometheus, Grafana, métricas e SLOs com evidências reais.
Consequentemente, não existe evidência de trace de `POST /donations` e o
tracing deve ser apresentado como pendência.

Próxima execução proposta:

1. fixar versões verificadas das imagens do Collector e do Jaeger;
2. criar namespace e manifests/Helm values para ambos;
3. adicionar OpenTelemetry ao middleware HTTP e ao envio SQS do Donation;
4. configurar `OTEL_EXPORTER_OTLP_ENDPOINT`;
5. executar `POST /donations` e comprovar o trace completo no Jaeger;
6. salvar a evidência em `docs/evidence/09-tracing/`.
