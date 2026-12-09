variable "project" {
  description = "Nombre del proyecto, usado como prefijo de los recursos."
  type        = string
  default     = "cloudlink"
}

variable "region" {
  description = "Región de AWS. Solo se admiten regiones situadas en la Unión Europea (RGPD)."
  type        = string
  default     = "eu-north-1"

  validation {
    condition = contains(
      ["eu-north-1", "eu-west-1", "eu-west-3", "eu-central-1", "eu-south-1", "eu-south-2"],
      var.region
    )
    error_message = "La región debe estar en la Unión Europea (Londres y Zúrich no lo están)."
  }
}

variable "vpc_cidr" {
  description = "Rango de direcciones de la VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "instance_type" {
  description = "Tipo de instancia. t3.small (2 GB) está incluido en el plan gratuito."
  type        = string
  default     = "t3.small"
}

variable "data_volume_size" {
  description = "Tamaño en GB del disco de datos."
  type        = number
  default     = 10
}

variable "http_allowed_cidrs" {
  description = "Rangos desde los que se puede acceder a la aplicación por HTTP."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
