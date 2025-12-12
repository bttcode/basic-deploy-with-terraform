variable "vpc_cidr" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "public_subnets_cidr" {
  type = map(string)
}

variable "private_subnets_cidr" {
  type = map(string)
}

variable "db_subnets_cidr" {
  type = map(string)
}