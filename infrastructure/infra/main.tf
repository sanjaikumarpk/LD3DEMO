resource "aws_vpc" "routeride" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "routeride-vpc" }
}

resource "aws_internet_gateway" "routeride" {
  vpc_id = aws_vpc.routeride.id
  tags   = { Name = "routeride-igw" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.routeride.id
  cidr_block              = "10.20.1.0/24"
  map_public_ip_on_launch = true
  tags                    = { Name = "routeride-public-subnet" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.routeride.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.routeride.id
  }

  tags = { Name = "routeride-public-route" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "routeride" {
  name_prefix = "routeride-v1-"
  description = "RouteRide HTTP and optional restricted SSH"
  vpc_id      = aws_vpc.routeride.id

  ingress {
    description = "HTTP from the approved client CIDR"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.client_cidr]
  }

  dynamic "ingress" {
    for_each = var.admin_cidr != "" ? [1] : []
    content {
      description = "SSH from the approved administrator CIDR"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [var.admin_cidr]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "routeride" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.routeride.id]
  key_name                    = var.key_name
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name
  associate_public_ip_address = true
  user_data                   = file("${path.module}/user_data.sh")
  user_data_replace_on_change = true

  tags = {
    Name    = "routeride-v1"
    Project = "RouteRide"
    Version = "1.0.0"
  }
}