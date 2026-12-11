output "vpc_id" {
  description = "Identifiant du VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Identifiants des sous-réseaux publics"
  value       = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  description = "Identifiants des sous-réseaux privés"
  value       = [for s in aws_subnet.private : s.id]
}

output "nat_gateway_id" {
  description = "Identifiant de la NAT Gateway (null si désactivée, ex. dev)"
  value       = one(aws_nat_gateway.main[*].id)
}
