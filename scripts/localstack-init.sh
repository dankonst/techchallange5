#!/bin/sh
set -eu

endpoint_url="${AWS_ENDPOINT_URL:?AWS_ENDPOINT_URL não definida}"
queue_name="${SQS_QUEUE_NAME:-solidarytech-donations-local}"
max_attempts=30
interval_seconds=2
attempt=1

while ! awslocal --endpoint-url="$endpoint_url" sqs list-queues >/dev/null 2>&1; do
  if [ "$attempt" -ge "$max_attempts" ]; then
    echo "LocalStack SQS indisponível após $max_attempts tentativas." >&2
    exit 1
  fi
  echo "Aguardando LocalStack SQS ($attempt/$max_attempts)..."
  attempt=$((attempt + 1))
  sleep "$interval_seconds"
done

awslocal --endpoint-url="$endpoint_url" sqs create-queue \
  --queue-name "$queue_name" >/dev/null

awslocal --endpoint-url="$endpoint_url" sqs get-queue-url \
  --queue-name "$queue_name" >/dev/null

echo "Fila SQS local pronta: $queue_name"
