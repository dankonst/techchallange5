# Observabilidade no EKS — resumo sanitizado

O `kube-prometheus-stack` 86.0.0 foi instalado no namespace `monitoring`.

Estado observado:

- Grafana: Pod `Running`, banco interno `ok`;
- Prometheus: Pod `Running`;
- Prometheus Operator: Pod `Running`;
- kube-state-metrics: Pod `Running`;
- node-exporter: 2 Pods `Running`;
- Alertmanager: desabilitado pelos values do projeto.

Os artefatos em `observability/` foram aplicados:

- ServiceMonitor `donation-service`;
- PrometheusRule `donation-service-slo`;
- ConfigMap `solidarytech-donation-dashboard`.

A API do Prometheus confirmou:

```text
donation-service targets: 1
donation-service targets up: 1
grupo donation-service.slo: carregado
regras SLO: 2
```

A API de health do Grafana respondeu com database `ok`. O dashboard SRE foi
descoberto pelo sidecar através do label `grafana_dashboard=1`.

Os objetivos continuam:

- disponibilidade do Hot Path: 99%;
- latência P95: abaixo de 500 ms;
- error budget: 1%.

Tracing distribuído e Velero não foram instalados nesta execução.
