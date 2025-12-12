resource "aws_security_group" "db_server" {
  name        = "rds-db-server-sg"
  description = "Allow inbound traffic from Web Servers only"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Traffic from Web Servers"
    from_port       = var.db_port
    to_port         = var.db_port
    protocol        = "tcp"
    security_groups = [var.web_server_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { 
    Name = "RDS-Security-Group" 
  }
}

resource "aws_db_subnet_group" "default" {
  name       = "db-subnet-group"
  subnet_ids = var.db_subnet_ids
  tags = {
    Name = "RDS Subnet Group"
  }
}

resource "aws_db_instance" "web_db" {
  allocated_storage      = 20
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t4g.micro"
  db_name                = var.db_name
  username               = var.db_username
  password               = var.db_password
  skip_final_snapshot    = true
  db_subnet_group_name   = aws_db_subnet_group.default.name
  vpc_security_group_ids = [aws_security_group.db_server.id]
  publicly_accessible    = false

  tags = {
    Name = "WebAppDB"
  }
}