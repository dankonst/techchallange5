output "endpoints" {
  description = "Endpoints dos bancos, sem incluir senhas."
  value       = { for name, database in aws_db_instance.this : name => database.address }
}

output "ports" {
  description = "Portas dos bancos."
  value       = { for name, database in aws_db_instance.this : name => database.port }
}

output "database_names" {
  description = "Nomes lógicos dos bancos."
  value       = { for name, database in aws_db_instance.this : name => database.db_name }
}

output "secret_arns" {
  description = "ARNs dos secrets gerenciados pelo RDS no Secrets Manager."
  value = {
    for name, database in aws_db_instance.this :
    name => database.master_user_secret[0].secret_arn
  }
  sensitive = true
}

output "security_group_id" {
  description = "Security group compartilhado pelas instâncias PostgreSQL."
  value       = aws_security_group.postgresql.id
}
