output "required_tags" {
  description = "Tags FinOps aplicadas globalmente pelo provider."
  value       = local.required_tags
}

output "vpc_id" {
  description = "ID da VPC."
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "Sub-redes públicas."
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Sub-redes privadas."
  value       = module.networking.private_subnet_ids
}

output "nat_gateway_public_ip" {
  description = "Primeiro IP do NAT Gateway, quando habilitado."
  value       = module.networking.nat_gateway_public_ip
}

output "nat_gateway_enabled" {
  description = "Indica se a saída por NAT está habilitada."
  value       = module.networking.nat_gateway_enabled
}

output "ecr_repository_urls" {
  description = "URLs dos três repositórios ECR compartilhados."
  value = var.manage_ecr_repositories ? module.ecr[0].repository_urls : {
    for name, repository in data.aws_ecr_repository.shared :
    name => repository.repository_url
  }
}

output "aws_region" {
  description = "Região AWS configurada."
  value       = var.aws_region
}

output "eks_cluster_name" {
  description = "Nome do cluster EKS."
  value       = try(module.eks[0].cluster_name, null)
}

output "eks_cluster_endpoint" {
  description = "Endpoint do cluster EKS."
  value       = try(module.eks[0].cluster_endpoint, null)
}

output "eks_cluster_certificate_authority_data" {
  description = "Certificate authority do cluster em base64."
  value       = try(module.eks[0].cluster_certificate_authority_data, null)
  sensitive   = true
}

output "eks_oidc_provider_arn" {
  description = "ARN do provider OIDC para IRSA."
  value       = try(module.eks[0].oidc_provider_arn, null)
}

output "eks_oidc_provider_url" {
  description = "URL do issuer OIDC para IRSA."
  value       = try(module.eks[0].oidc_provider_url, null)
}

output "eks_node_group_name" {
  description = "Nome do node group gerenciado."
  value       = try(module.eks[0].node_group_name, null)
}

output "eks_node_ami_type" {
  description = "AMI gerenciada usada pelo node group."
  value       = try(module.eks[0].node_ami_type, null)
}

output "eks_cluster_role_arn" {
  description = "Role usada pelo control plane EKS."
  value       = try(module.eks[0].cluster_role_arn, null)
}

output "eks_node_role_arn" {
  description = "Role usada pelo node group."
  value       = try(module.eks[0].node_role_arn, null)
}

output "kubeconfig_commands" {
  description = "Comandos documentais; não são executados pelo Terraform."
  value       = try(module.eks[0].kubeconfig_commands, [])
}

output "rds_endpoints" {
  description = "Endpoints PostgreSQL por domínio."
  value       = try(module.rds[0].endpoints, {})
}

output "rds_ports" {
  description = "Portas PostgreSQL por domínio."
  value       = try(module.rds[0].ports, {})
}

output "rds_database_names" {
  description = "Nomes dos bancos por domínio."
  value       = try(module.rds[0].database_names, {})
}

output "rds_secret_arns" {
  description = "ARNs dos secrets gerenciados; nunca contém senhas."
  value       = try(module.rds[0].secret_arns, {})
  sensitive   = true
}

output "sqs_queue_url" {
  description = "URL da fila de doações."
  value       = module.sqs.queue_url
}

output "sqs_queue_arn" {
  description = "ARN da fila de doações."
  value       = module.sqs.queue_arn
}

output "sqs_dlq_arn" {
  description = "ARN da DLQ."
  value       = module.sqs.dlq_arn
}

output "dynamodb_table_name" {
  description = "Nome da tabela de voluntários."
  value       = module.dynamodb.table_name
}

output "dynamodb_table_arn" {
  description = "ARN da tabela de voluntários."
  value       = module.dynamodb.table_arn
}

output "service_account_role_arns" {
  description = "Roles IRSA que serão usadas pelos manifests Kubernetes."
  value       = try(module.iam[0].service_account_role_arns, {})
}

output "velero_bucket_name" {
  description = "Bucket futuro de backups do Velero."
  value       = try(module.backup[0].bucket_name, null)
}

output "velero_bucket_arn" {
  description = "ARN do bucket futuro de backups."
  value       = try(module.backup[0].bucket_arn, null)
}

output "velero_role_arn" {
  description = "Role IRSA futura do Velero."
  value       = try(module.backup[0].velero_role_arn, null)
}

output "cloudwatch_log_group_names" {
  description = "Log groups básicos de aplicação."
  value       = try(module.observability[0].log_group_names, {})
}
