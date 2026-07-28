output "bucket_name" {
  description = "Nome globalmente único do bucket de backups."
  value       = aws_s3_bucket.velero.id
}

output "bucket_arn" {
  description = "ARN do bucket de backups."
  value       = aws_s3_bucket.velero.arn
}

output "velero_role_arn" {
  description = "ARN da role IRSA do Velero, ou null quando desabilitada."
  value       = local.velero_role_arn
}
