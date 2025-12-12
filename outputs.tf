output "vpc_id" {
  description = "The ID of the VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "List of Public Subnet IDs for Load Balancer."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "List of Private Web Subnet IDs for EC2 Instances."
  value       = module.vpc.private_subnet_ids
}

output "db_subnet_ids" {
  description = "List of Private DB Subnet IDs for RDS."
  value       = module.vpc.db_subnet_ids
}

output "rds_endpoint" {
  value = module.rds.rds_endpoint
}

output "db_security_group_id" {
  value = module.rds.db_security_group_id
}

output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer"
  value       = module.app.alb_dns_name
}

output "web_server_security_group_id" {
  description = "The Security Group ID of the EC2 Web Server."
  value       = module.app.web_server_security_group_id
}