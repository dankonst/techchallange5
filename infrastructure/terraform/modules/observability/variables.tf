variable "name_prefix" {
  description = "Prefixo dos log groups."
  type        = string
}

variable "service_names" {
  description = "Serviços com log group reservado."
  type        = set(string)
}

variable "retention_days" {
  description = "Retenção dos logs em dias."
  type        = number
  default     = 30

  validation {
    condition = contains([
      1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731,
      1096, 1827, 2192, 2557, 2922, 3288, 3653,
    ], var.retention_days)
    error_message = "retention_days deve ser um valor aceito pelo CloudWatch Logs."
  }
}
