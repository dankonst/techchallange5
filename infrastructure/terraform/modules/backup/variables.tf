variable "bucket_name_prefix" {
  description = "Prefixo não pessoal usado no bucket globalmente único."
  type        = string

  validation {
    condition     = length(var.bucket_name_prefix) <= 35
    error_message = "bucket_name_prefix deve ter no máximo 35 caracteres."
  }
}

variable "role_name_prefix" {
  description = "Prefixo da role IRSA do Velero."
  type        = string
}

variable "enable_velero_irsa" {
  description = "Habilita a role IRSA do Velero sem afetar o bucket de backup."
  type        = bool
  default     = true
}

variable "oidc_provider_arn" {
  description = "ARN do provider OIDC do EKS."
  type        = string
  default     = null
  nullable    = true
}

variable "oidc_provider_url" {
  description = "URL do issuer OIDC do EKS."
  type        = string
  default     = null
  nullable    = true
}

variable "kubernetes_namespace" {
  description = "Namespace futuro do Velero."
  type        = string
  default     = "velero"
}

variable "service_account_name" {
  description = "Service account futura do Velero."
  type        = string
  default     = "velero"
}

variable "noncurrent_version_expiration_days" {
  description = "Dias até remover versões antigas de objetos."
  type        = number
  default     = 30
}

variable "force_destroy" {
  description = "Permite exclusão do bucket com objetos."
  type        = bool
  default     = false
}

variable "existing_velero_role_arn" {
  description = "Role preexistente do Velero; quando informada, o módulo não a altera."
  type        = string
  default     = null
  nullable    = true
}
