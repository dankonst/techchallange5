output "vpc_id" {
  description = "ID da VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "CIDR da VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "IDs ordenados das sub-redes públicas."
  value       = [for index in range(length(var.public_subnet_cidrs)) : aws_subnet.public[tostring(index)].id]
}

output "private_subnet_ids" {
  description = "IDs ordenados das sub-redes privadas."
  value       = [for index in range(length(var.private_subnet_cidrs)) : aws_subnet.private[tostring(index)].id]
}

output "nat_gateway_enabled" {
  description = "Indica se a saída privada por NAT Gateway está habilitada."
  value       = var.enable_nat_gateway
}

output "nat_gateway_public_ip" {
  description = "Primeiro IP público do NAT Gateway, quando habilitado."
  value       = try(aws_eip.nat[0].public_ip, null)
}

output "nat_gateway_public_ips" {
  description = "IPs públicos dos NAT Gateways."
  value       = aws_eip.nat[*].public_ip
}
