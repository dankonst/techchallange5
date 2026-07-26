variable "name_prefix" {
  description = "Prefixo usado nos recursos RDS."
  type        = string
}

variable "vpc_id" {
  description = "ID da VPC."
  type        = string
}

variable "subnet_ids" {
  description = "Sub-redes privadas usadas pelo DB subnet group."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "RDS requer pelo menos duas sub-redes em zonas distintas."
  }
}

variable "allowed_security_group_ids" {
  description = "Security groups autorizados a acessar PostgreSQL."
  type        = set(string)
  default     = []
}

variable "databases" {
  description = "Bancos isolados por domínio."
  type = map(object({
    database_name   = string
    master_username = string
  }))
}

variable "engine_version" {
  description = "Versão do PostgreSQL."
  type        = string
}

variable "instance_class" {
  description = "Classe das instâncias RDS."
  type        = string
}

variable "allocated_storage" {
  description = "Armazenamento inicial em GiB."
  type        = number
}

variable "max_allocated_storage" {
  description = "Limite de autoscaling do armazenamento em GiB."
  type        = number
}

variable "multi_az" {
  description = "Habilita réplica síncrona Multi-AZ."
  type        = bool
}

variable "backup_retention_period" {
  description = "Retenção de backups automáticos em dias."
  type        = number
}

variable "deletion_protection" {
  description = "Habilita proteção contra exclusão."
  type        = bool
}

variable "skip_final_snapshot" {
  description = "Ignora snapshot final durante exclusão autorizada."
  type        = bool
}

variable "performance_insights_enabled" {
  description = "Habilita Performance Insights."
  type        = bool
  default     = false
}
