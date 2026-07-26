variable "name_prefix" {
  description = "Prefixo das roles de workload."
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN do provider OIDC do EKS."
  type        = string
}

variable "oidc_provider_url" {
  description = "URL do issuer OIDC do EKS."
  type        = string
}

variable "kubernetes_namespace" {
  description = "Namespace das service accounts."
  type        = string
  default     = "solidarytech"
}

variable "donation_service_account_name" {
  description = "Service account do donation-service."
  type        = string
  default     = "donation-service"
}

variable "ngo_service_account_name" {
  description = "Service account do ngo-service."
  type        = string
  default     = "ngo-service"
}

variable "volunteer_service_account_name" {
  description = "Service account do volunteer-service."
  type        = string
  default     = "volunteer-service"
}

variable "sqs_queue_arn" {
  description = "ARN da fila que recebe eventos de doação."
  type        = string
}

variable "dynamodb_table_arn" {
  description = "ARN da tabela de voluntários."
  type        = string
}

variable "donation_secret_arns" {
  description = "Secrets que podem ser lidos pelo donation-service."
  type        = set(string)
  default     = []
}

variable "ngo_secret_arns" {
  description = "Secrets que podem ser lidos pelo ngo-service."
  type        = set(string)
  default     = []
}

variable "existing_role_arns" {
  description = "Roles preexistentes por workload; quando informadas, o módulo não as altera."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for key in keys(var.existing_role_arns) :
      contains(["donation", "ngo", "volunteer"], key)
    ])
    error_message = "As chaves permitidas são donation, ngo e volunteer."
  }
}
