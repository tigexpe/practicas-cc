variable "project" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "http_allowed_cidrs" {
  type = list(string)
}
