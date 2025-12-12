variable "aws_region" {
  description = "AWS region for deployment."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets_cidr" {
  description = "Map of Public Subnet CIDR blocks (key: AZ suffix, value: CIDR)."
  type        = map(string)
  default = {
    a = "10.0.1.0/24"
    b = "10.0.3.0/24"
  }
}

variable "private_subnets_cidr" {
  description = "Map of Private Web Subnet CIDR blocks."
  type        = map(string)
  default = {
    a = "10.0.2.0/24"
    b = "10.0.4.0/24"
  }
}

variable "db_subnets_cidr" {
  description = "Map of Private DB Subnet CIDR blocks."
  type        = map(string)
  default = {
    a = "10.0.5.0/24"
    b = "10.0.6.0/24"
  }
}

# ---------------------------------------------------- #

variable "db_name" {
  description = "Name of DB."
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Username access to DB."
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "Password access to DB."
  type        = string
  default     = "password"
  sensitive   = true
}

# ---------------------------------------------------- #

variable "web_port" {
  description = "Number of port access to web application."
  type        = number
  default     = 8080
}