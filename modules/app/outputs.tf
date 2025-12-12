output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer"
  value       = aws_lb.web_alb.dns_name
}

output "web_server_security_group_id" {
  description = "The Security Group ID of the EC2 Web Server."
  value       = aws_security_group.web_server.id
}