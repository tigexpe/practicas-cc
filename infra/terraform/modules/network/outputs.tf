output "public_subnet_id" {
  # La instancia necesita salida a Internet al arrancar para instalar Docker.
  depends_on = [aws_route_table_association.public]
  value      = aws_subnet.public.id
}

output "security_group_id" {
  value = aws_security_group.app.id
}

output "availability_zone" {
  value = local.az
}
