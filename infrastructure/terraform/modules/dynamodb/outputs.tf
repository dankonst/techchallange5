output "table_name" {
  description = "Nome da tabela de voluntários."
  value       = aws_dynamodb_table.volunteers.name
}

output "table_arn" {
  description = "ARN da tabela de voluntários."
  value       = aws_dynamodb_table.volunteers.arn
}
