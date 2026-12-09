output "instance_id" {
  description = "Identificador de la instancia."
  value       = module.compute.instance_id
}

output "public_ip" {
  description = "IP pública de la instancia."
  value       = module.compute.public_ip
}

output "security_group_id" {
  description = "Grupo de seguridad usado en el experimento de deriva."
  value       = module.network.security_group_id
}

output "connect_command" {
  description = "Abre una consola en la instancia sin SSH (requiere el Session Manager plugin)."
  value       = "aws ssm start-session --region ${var.region} --target ${module.compute.instance_id}"
}
