output "donation_role_arn" {
  description = "Role IRSA do donation-service."
  value       = local.workload_role_arns["donation"]
}

output "ngo_role_arn" {
  description = "Role IRSA do ngo-service."
  value       = local.workload_role_arns["ngo"]
}

output "volunteer_role_arn" {
  description = "Role IRSA do volunteer-service."
  value       = local.workload_role_arns["volunteer"]
}

output "service_account_role_arns" {
  description = "Mapa usado para anotar service accounts Kubernetes futuras."
  value = {
    donation-service  = local.workload_role_arns["donation"]
    ngo-service       = local.workload_role_arns["ngo"]
    volunteer-service = local.workload_role_arns["volunteer"]
  }
}
