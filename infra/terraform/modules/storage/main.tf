# Disco independiente: los datos sobreviven si se reemplaza la instancia.
resource "aws_ebs_volume" "data" {
  availability_zone = var.availability_zone
  size              = var.size
  type              = "gp3"
  encrypted         = true

  tags = { Name = "${var.project}-data" }
}
