variable "name_prefix" {
  description = "Prefixo derivado de projeto e ambiente."
  type        = string
}

variable "message_retention_seconds" {
  description = "Retenção das mensagens da fila principal."
  type        = number
  default     = 345600
}

variable "dlq_message_retention_seconds" {
  description = "Retenção das mensagens da dead-letter queue."
  type        = number
  default     = 1209600
}

variable "visibility_timeout_seconds" {
  description = "Tempo de invisibilidade após o recebimento."
  type        = number
  default     = 60
}

variable "max_receive_count" {
  description = "Quantidade de recebimentos antes do envio à DLQ."
  type        = number
  default     = 5

  validation {
    condition     = var.max_receive_count >= 1
    error_message = "max_receive_count deve ser maior ou igual a 1."
  }
}
