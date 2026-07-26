variable "name_prefix" {
  description = "Prefixo usado nos nomes dos recursos de rede."
  type        = string
}

variable "cluster_name" {
  description = "Nome do cluster EKS usado nas tags de descoberta das sub-redes."
  type        = string
}

variable "vpc_cidr" {
  description = "Bloco CIDR IPv4 da VPC."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr deve ser um bloco CIDR IPv4 válido."
  }
}

variable "availability_zones" {
  description = "Zonas de disponibilidade usadas pelas sub-redes."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "Informe pelo menos duas zonas de disponibilidade."
  }
}

variable "public_subnet_cidrs" {
  description = "Blocos CIDR das sub-redes públicas, na ordem das zonas."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Blocos CIDR das sub-redes privadas, na ordem das zonas."
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Cria um único NAT Gateway para a saída das sub-redes privadas."
  type        = bool
  default     = false
}

variable "nat_gateway_per_az" {
  description = "Cria um NAT Gateway por zona quando a saída estiver habilitada."
  type        = bool
  default     = false
}
