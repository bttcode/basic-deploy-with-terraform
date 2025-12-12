output "rds_endpoint" {
  description = "The DNS address of the RDS instance for application connection."
  value       = aws_db_instance.web_db.address
}

output "db_security_group_id" {
  description = "The Security Group ID of the RDS database."
  value       = aws_security_group.db_server.id
}