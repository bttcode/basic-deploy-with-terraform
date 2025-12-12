resource "aws_security_group" "alb" {
  name        = "alb-sg"
  description = "Allow all inbound HTTP/HTTPS traffic"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "web_server" {
  name        = "ec2-web-server-sg"
  description = "Allow traffic only from ALB"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = var.web_port
    to_port         = var.web_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ------------------------------------------------------ #

data "local_file" "app_py" {
  filename = "${path.module}/scripts/app.py"
}

data "template_file" "user_data_script" {
  template = file("${path.module}/scripts/setup_web_server.sh")
  vars = {
    web_port       = var.web_port

    db_endpoint = var.rds_endpoint
    db_name     = var.db_name
    db_user     = var.db_username
    db_password = var.db_password

    app_code    = data.local_file.app_py.content
  }
}

resource "aws_instance" "web_server" {
  ami                  = "ami-068c0051b15cdb816"
  instance_type        = "t3.micro"

  subnet_id            = var.private_subnet_ids[0]

  security_groups      = [aws_security_group.web_server.id]
  user_data            = data.template_file.user_data_script.rendered

  tags = {
    Name = "Web-Server-EC2"
  }
}

# ------------------------------------------------------ #

resource "aws_lb" "web_alb" {
  name               = "simple-web-app-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]

  subnets            = var.public_subnet_ids

  tags = {
    Name = "Web-Application-Load-Balancer"
  }
}

resource "aws_lb_target_group" "web_tg" {
  name     = "web-app-target-group"
  port     = var.web_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    path     = "/"
    protocol = "HTTP"
    matcher  = "200"
  }
}

resource "aws_lb_target_group_attachment" "web_attach" {
  target_group_arn = aws_lb_target_group.web_tg.arn
  target_id        = aws_instance.web_server.id
  port             = var.web_port
}

resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.web_alb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}