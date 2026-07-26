output "state_bucket_name" {
  description = "Nome do bucket de estado."
  value       = aws_s3_bucket.terraform_state.id
}

output "state_bucket_arn" {
  description = "ARN do bucket de estado."
  value       = aws_s3_bucket.terraform_state.arn
}

output "backend_configuration" {
  description = "Valores não sensíveis para os arquivos backend.hcl."
  value = {
    bucket       = aws_s3_bucket.terraform_state.id
    region       = var.aws_region
    encrypt      = true
    use_lockfile = true
  }
}
