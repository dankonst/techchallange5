variable "project_name" {
  description = "Nome do projeto usado em nomes e tags."
  type        = string
  default     = "SolidaryTech"
}

variable "environment" {
  description = "Ambiente desta configuração."
  type        = string
  default     = "development"

  validation {
    condition     = var.environment == "development"
    error_message = "Este diretório aceita somente environment = development."
  }
}

variable "cost_center" {
  description = "Centro de custo FinOps."
  type        = string
  default     = "NGO-Core"
}

variable "owner" {
  description = "Responsável lógico pelos recursos."
  type        = string
  default     = "Postech-Team"
}

variable "aws_region" {
  description = "Região AWS alvo."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR da VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "availability_zones" {
  description = "Zonas usadas no ambiente."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDRs das sub-redes públicas."
  type        = list(string)
  default     = ["10.20.0.0/24", "10.20.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDRs das sub-redes privadas."
  type        = list(string)
  default     = ["10.20.10.0/24", "10.20.11.0/24"]
}

variable "enable_nat_gateway" {
  description = "Habilita um NAT Gateway único para saída privada."
  type        = bool
  default     = true
}

variable "nat_gateway_per_az" {
  description = "Cria um NAT Gateway por zona; false mantém o MVP econômico."
  type        = bool
  default     = false
}

variable "manage_ecr_repositories" {
  description = "Gerencia os três repositórios ECR compartilhados."
  type        = bool
  default     = true
}

variable "ecr_images_to_keep" {
  description = "Quantidade de imagens mantidas por repositório."
  type        = number
  default     = 15
}

variable "enable_eks" {
  description = "Habilita o cluster e node group EKS."
  type        = bool
  default     = true
}

variable "kubernetes_version" {
  description = "Versão parametrizada do Kubernetes."
  type        = string
  default     = "1.34"
}

variable "cluster_endpoint_private_access" {
  description = "Habilita acesso privado à API do EKS."
  type        = bool
  default     = true
}

variable "cluster_endpoint_public_access" {
  description = "Habilita acesso público controlado à API do EKS."
  type        = bool
  default     = true
}

variable "admin_cidrs" {
  description = "CIDRs IPv4 /32 autorizados no endpoint público do EKS."
  type        = list(string)

  validation {
    condition = alltrue([
      for cidr in var.admin_cidrs :
      can(cidrnetmask(cidr)) && can(regex("/32$", cidr)) && cidr != "0.0.0.0/0"
    ])
    error_message = "admin_cidrs aceita somente CIDRs IPv4 válidos no formato x.x.x.x/32."
  }
}

variable "existing_eks_cluster_role_arn" {
  description = "Role EKS preexistente para exceção acadêmica; null cria role dedicada."
  type        = string
  default     = null
  nullable    = true
}

variable "existing_eks_node_role_arn" {
  description = "Role EC2 preexistente para exceção acadêmica; null cria role dedicada."
  type        = string
  default     = null
  nullable    = true
}

variable "existing_workload_role_arns" {
  description = "Roles preexistentes por workload; devem ter trust/policies já validados."
  type        = map(string)
  default     = {}
}

variable "existing_velero_role_arn" {
  description = "Role preexistente do Velero; null cria role IRSA dedicada."
  type        = string
  default     = null
  nullable    = true
}

variable "enable_workload_irsa" {
  description = "Habilita OIDC e roles IRSA; desativado somente na contingência AWS Academy."
  type        = bool
  default     = true
}

variable "use_public_node_subnets" {
  description = "Executa apenas os nodes em sub-redes públicas; exceção para o ambiente AWS Academy."
  type        = bool
  default     = false
}

variable "enable_control_plane_logs" {
  description = "Habilita logs do control plane."
  type        = bool
  default     = false
}

variable "cluster_log_types" {
  description = "Tipos de logs do control plane."
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

variable "cluster_admin_principal_arns" {
  description = "ARNs IAM explicitamente autorizados como administradores."
  type        = set(string)
  default     = []
}

variable "use_spot" {
  description = "Usa capacidade Spot no node group."
  type        = bool
  default     = false
}

variable "node_instance_types" {
  description = "Tipos de instância do node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_ami_type" {
  description = "AMI gerenciada explícita do node group x86_64."
  type        = string
  default     = "AL2023_x86_64_STANDARD"
}

variable "node_min_size" {
  description = "Quantidade mínima de nodes."
  type        = number
  default     = 2
}

variable "node_desired_size" {
  description = "Quantidade desejada de nodes."
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Quantidade máxima de nodes."
  type        = number
  default     = 3
}

variable "node_disk_size" {
  description = "Disco raiz de cada node em GiB."
  type        = number
  default     = 40
}

variable "enable_rds" {
  description = "Habilita os dois bancos RDS PostgreSQL."
  type        = bool
  default     = true
}

variable "enable_ngo_rds" {
  description = "Habilita individualmente o RDS do ngo-service."
  type        = bool
  default     = true
}

variable "enable_donation_rds" {
  description = "Habilita individualmente o RDS do donation-service."
  type        = bool
  default     = true
}

variable "postgres_engine_version" {
  description = "Versão do PostgreSQL no RDS."
  type        = string
  default     = "16.9"
}

variable "rds_instance_class" {
  description = "Classe das instâncias RDS."
  type        = string
  default     = "db.t4g.micro"
}

variable "rds_allocated_storage" {
  description = "Armazenamento inicial por banco em GiB."
  type        = number
  default     = 20
}

variable "rds_max_allocated_storage" {
  description = "Limite de autoscaling por banco em GiB."
  type        = number
  default     = 50
}

variable "rds_multi_az" {
  description = "Habilita Multi-AZ nos bancos."
  type        = bool
  default     = false
}

variable "rds_backup_retention_days" {
  description = "Retenção de backups automáticos do RDS."
  type        = number
  default     = 7
}

variable "enable_deletion_protection" {
  description = "Habilita proteção contra exclusão em recursos compatíveis."
  type        = bool
  default     = false
}

variable "rds_skip_final_snapshot" {
  description = "Ignora snapshot final em uma exclusão autorizada."
  type        = bool
  default     = true
}

variable "rds_performance_insights_enabled" {
  description = "Habilita Performance Insights."
  type        = bool
  default     = false
}

variable "sqs_message_retention_seconds" {
  description = "Retenção das mensagens da fila principal."
  type        = number
  default     = 345600
}

variable "sqs_visibility_timeout_seconds" {
  description = "Visibility timeout da fila principal."
  type        = number
  default     = 60
}

variable "sqs_max_receive_count" {
  description = "Recebimentos antes do redrive para a DLQ."
  type        = number
  default     = 5
}

variable "dynamodb_point_in_time_recovery_enabled" {
  description = "Habilita PITR na tabela de voluntários."
  type        = bool
  default     = false
}

variable "enable_backup" {
  description = "Habilita bucket e role IRSA do Velero."
  type        = bool
  default     = true
}

variable "backup_noncurrent_expiration_days" {
  description = "Retenção de versões antigas dos backups."
  type        = number
  default     = 30
}

variable "enable_observability" {
  description = "Habilita log groups básicos dos serviços."
  type        = bool
  default     = true
}

variable "cloudwatch_log_retention_days" {
  description = "Retenção dos logs de aplicação e EKS."
  type        = number
  default     = 7
}
