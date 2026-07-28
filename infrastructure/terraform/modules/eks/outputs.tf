output "cluster_name" {
  description = "Nome do cluster EKS."
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "Endpoint da API Kubernetes."
  value       = aws_eks_cluster.this.endpoint
}

output "aws_region" {
  description = "Região AWS do cluster."
  value       = var.aws_region
}

output "cluster_certificate_authority_data" {
  description = "Certificate authority codificada em base64."
  value       = aws_eks_cluster.this.certificate_authority[0].data
  sensitive   = true
}

output "oidc_provider_arn" {
  description = "ARN do provider OIDC usado pelo IRSA."
  value       = try(aws_iam_openid_connect_provider.eks[0].arn, null)
}

output "oidc_provider_url" {
  description = "URL do issuer OIDC."
  value       = var.enable_oidc_provider ? aws_eks_cluster.this.identity[0].oidc[0].issuer : null
}

output "node_group_name" {
  description = "Nome do node group gerenciado."
  value       = aws_eks_node_group.this.node_group_name
}

output "cluster_role_arn" {
  description = "ARN da role usada pelo control plane."
  value       = local.cluster_role_arn
}

output "node_role_arn" {
  description = "ARN da role usada pelo node group."
  value       = local.node_role_arn
}

output "node_ami_type" {
  description = "Tipo da AMI gerenciada pelo node group."
  value       = aws_eks_node_group.this.ami_type
}

output "workload_security_group_id" {
  description = "Security group associado aos nodes de workload."
  value       = aws_security_group.workloads.id
}

output "kubeconfig_commands" {
  description = "Comandos documentais para configurar kubeconfig após autorização."
  value = [
    "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.this.name}",
    "kubectl config use-context arn:aws:eks:${var.aws_region}:<AWS_ACCOUNT_ID>:cluster/${aws_eks_cluster.this.name}",
  ]
}
