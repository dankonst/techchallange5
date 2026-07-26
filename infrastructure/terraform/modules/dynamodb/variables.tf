variable "table_name" {
  description = "Nome da tabela de voluntários."
  type        = string
}

variable "point_in_time_recovery_enabled" {
  description = "Habilita recuperação point-in-time."
  type        = bool
  default     = true
}

variable "deletion_protection_enabled" {
  description = "Habilita proteção contra exclusão da tabela."
  type        = bool
  default     = false
}
