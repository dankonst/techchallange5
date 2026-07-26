# Observability

Reserva log groups do CloudWatch para os três microsserviços com retenção
configurável. O CloudWatch aplica criptografia server-side por padrão. Logs do
control plane e sua retenção são tratados no módulo EKS.

Dashboards, alarmes, Prometheus, Grafana e OpenTelemetry não são instalados
nesta fase para evitar recursos sem telemetria real ou critérios operacionais
validados.
