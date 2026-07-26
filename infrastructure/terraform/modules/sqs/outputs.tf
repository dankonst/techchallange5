output "queue_url" {
  description = "URL da fila principal de doações."
  value       = aws_sqs_queue.donations.id
}

output "queue_arn" {
  description = "ARN da fila principal de doações."
  value       = aws_sqs_queue.donations.arn
}

output "dlq_arn" {
  description = "ARN da dead-letter queue."
  value       = aws_sqs_queue.dlq.arn
}

output "dlq_url" {
  description = "URL da dead-letter queue."
  value       = aws_sqs_queue.dlq.id
}
