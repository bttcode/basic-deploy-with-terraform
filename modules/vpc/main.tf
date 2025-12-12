resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { 
    Name = "WebApp-VPC" 
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id
  tags = { 
    Name = "WebApp-IGW" 
  }
}

resource "aws_eip" "nat" {
  domain = "vpc"
  tags = { 
    Name = "WebApp-NAT-EIP" 
  }
}

resource "aws_nat_gateway" "gw" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public["a"].id 
  depends_on    = [aws_internet_gateway.gw]
  tags = { 
    Name = "WebApp-NAT-GW" 
  }
}

resource "aws_subnet" "public" {
  for_each                = var.public_subnets_cidr
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = "${var.aws_region}${each.key}"
  map_public_ip_on_launch = true
  tags = { 
    Name = "Public-${upper(each.key)}" 
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  tags = { 
    Name = "Public-RT" 
  }
}

resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_subnet" "private" {
  for_each          = var.private_subnets_cidr
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  availability_zone = "${var.aws_region}${each.key}"
  tags = { 
    Name = "Private-Web-${upper(each.key)}" 
  }
}

resource "aws_subnet" "db" {
  for_each          = var.db_subnets_cidr
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  availability_zone = "${var.aws_region}${each.key}"
  tags = { 
    Name = "Private-DB-${upper(each.key)}" 
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.gw.id
  }
  tags = { 
    Name = "Private-RT" 
  }
}

resource "aws_route_table_association" "private_web" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}
resource "aws_route_table_association" "private_db" {
  for_each       = aws_subnet.db
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}