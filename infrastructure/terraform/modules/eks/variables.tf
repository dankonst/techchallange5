variable "cluster_name" {
  description = "Nome do cluster EKS."
  type        = string
}

variable "aws_region" {
  description = "Região AWS do cluster."
  type        = string
}

variable "kubernetes_version" {
  description = "Versão do Kubernetes no EKS."
  type        = string
}

variable "vpc_id" {
  description = "ID da VPC."
  type        = string
}

variable "private_subnet_ids" {
  description = "Sub-redes privadas do cluster e node group."
  type        = list(string)
}

variable "endpoint_private_access" {
  description = "Habilita o endpoint privado da API."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Habilita o endpoint público da API."
  type        = bool
  default     = false
}

variable "public_access_cidrs" {
  description = "CIDRs autorizados quando o endpoint público estiver habilitado."
  type        = list(string)
  default     = ["127.0.0.1/32"]

  validation {
    condition     = length(var.public_access_cidrs) > 0 && !contains(var.public_access_cidrs, "0.0.0.0/0")
    error_message = "Informe uma allowlist explícita; 0.0.0.0/0 não é aceito."
  }
}

variable "enable_control_plane_logs" {
  description = "Habilita logs do control plane."
  type        = bool
  default     = true
}

variable "cluster_log_types" {
  description = "Tipos de logs do control plane."
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

variable "log_retention_days" {
  description = "Retenção do log group do control plane."
  type        = number
  default     = 30
}

variable "cluster_admin_principal_arns" {
  description = "ARNs IAM que receberão acesso administrativo via EKS Access API."
  type        = set(string)
  default     = []
}

variable "node_instance_types" {
  description = "Tipos de instância permitidos no node group."
  type        = list(string)
}

variable "node_capacity_type" {
  description = "Capacidade ON_DEMAND ou SPOT."
  type        = string

  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.node_capacity_type)
    error_message = "node_capacity_type deve ser ON_DEMAND ou SPOT."
  }
}

variable "node_min_size" {
  description = "Quantidade mínima de nodes."
  type        = number
}

variable "node_desired_size" {
  description = "Quantidade desejada de nodes."
  type        = number
}

variable "node_max_size" {
  description = "Quantidade máxima de nodes."
  type        = number
}

variable "node_disk_size" {
  description = "Tamanho do volume raiz dos nodes em GiB."
  type        = number
  default     = 40
}

variable "environment" {
  description = "Ambiente usado nos labels do node group."
  type        = string
}
