output "donation_role_arn" {
  description = "Role IRSA do donation-service."
  value       = aws_iam_role.workload["donation"].arn
}

output "ngo_role_arn" {
  description = "Role IRSA do ngo-service."
  value       = aws_iam_role.workload["ngo"].arn
}

output "volunteer_role_arn" {
  description = "Role IRSA do volunteer-service."
  value       = aws_iam_role.workload["volunteer"].arn
}

output "service_account_role_arns" {
  description = "Mapa usado para anotar service accounts Kubernetes futuras."
  value = {
    donation-service  = aws_iam_role.workload["donation"].arn
    ngo-service       = aws_iam_role.workload["ngo"].arn
    volunteer-service = aws_iam_role.workload["volunteer"].arn
  }
}
