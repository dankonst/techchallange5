variable "aws_region" {
  description = "Região do bucket de estado."
  type        = string
  default     = "us-east-1"
}

variable "state_bucket_name" {
  description = "Nome globalmente único e não pessoal do bucket de estado."
  type        = string

  validation {
    condition = (
      length(var.state_bucket_name) >= 3 &&
      length(var.state_bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.state_bucket_name))
    )
    error_message = "Use um nome S3 válido, globalmente único e sem dados pessoais."
  }
}

variable "environment" {
  description = "Tag de ambiente aplicada ao bootstrap."
  type        = string
  default     = "development"

  validation {
    condition     = contains(["development", "production"], var.environment)
    error_message = "environment deve ser development ou production."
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
