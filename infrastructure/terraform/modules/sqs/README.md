# SQS

Cria a fila de eventos de doação e sua DLQ, com nomes derivados do projeto e
ambiente. Ambas usam criptografia gerenciada pelo SQS e negam transporte sem
TLS. A fila principal possui redrive configurável e somente ela é autorizada a
usar a DLQ como destino.

As políticas de acesso positivo ficam nas roles específicas de workload do
módulo IAM; não há permissão pública de envio ou consumo.
