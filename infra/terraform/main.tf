module "network" {
  source = "./modules/network"

  project            = var.project
  vpc_cidr           = var.vpc_cidr
  http_allowed_cidrs = var.http_allowed_cidrs
}

module "storage" {
  source = "./modules/storage"

  project           = var.project
  availability_zone = module.network.availability_zone
  size              = var.data_volume_size
}

module "compute" {
  source = "./modules/compute"

  project           = var.project
  instance_type     = var.instance_type
  subnet_id         = module.network.public_subnet_id
  security_group_id = module.network.security_group_id
  data_volume_id    = module.storage.volume_id
}
