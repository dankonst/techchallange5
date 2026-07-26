output "log_group_names" {
  description = "Nomes dos log groups por serviço."
  value       = { for name, log_group in aws_cloudwatch_log_group.services : name => log_group.name }
}

output "log_group_arns" {
  description = "ARNs dos log groups por serviço."
  value       = { for name, log_group in aws_cloudwatch_log_group.services : name => log_group.arn }
}
