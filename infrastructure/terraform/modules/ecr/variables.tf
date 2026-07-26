variable "repository_names" {
  description = "Nomes dos repositórios ECR."
  type        = set(string)

  validation {
    condition     = length(var.repository_names) > 0
    error_message = "Informe pelo menos um repositório ECR."
  }
}

variable "images_to_keep" {
  description = "Quantidade máxima de imagens mantidas em cada repositório."
  type        = number
  default     = 20

  validation {
    condition     = var.images_to_keep >= 1
    error_message = "images_to_keep deve ser maior ou igual a 1."
  }
}

variable "force_delete" {
  description = "Permite apagar repositórios com imagens; deve permanecer falso em produção."
  type        = bool
  default     = false
}
