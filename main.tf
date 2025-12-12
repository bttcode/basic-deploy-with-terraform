provider "aws" {
  region = var.aws_region
}

data "aws_region" "current" {}

module "vpc" {
  source = "./modules/vpc"

  vpc_cidr             = var.vpc_cidr
  public_subnets_cidr  = var.public_subnets_cidr
  private_subnets_cidr = var.private_subnets_cidr
  db_subnets_cidr      = var.db_subnets_cidr
  aws_region           = data.aws_region.current.name
}

module "rds" {
  source = "./modules/rds"

  vpc_id                       = module.vpc.vpc_id
  db_subnet_ids                = module.vpc.db_subnet_ids
  web_server_security_group_id = module.app.web_server_security_group_id

  db_name     = var.db_name
  db_username = var.db_username
  db_password = var.db_password
}

module "app" {
  source = "./modules/app"

  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  rds_endpoint = module.rds.rds_endpoint
  db_name      = var.db_name
  db_username  = var.db_username
  db_password  = var.db_password

  web_port       = var.web_port
}