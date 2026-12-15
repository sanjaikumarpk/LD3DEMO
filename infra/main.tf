terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  release_name  = "routeride-releases-${var.bucket_prefix}"
  recovery_name = "routeride-recovery-${var.bucket_prefix}"
  evidence_name = "routeride-evidence-${var.bucket_prefix}"
}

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
  description = "RouteRide v1 HTTP and restricted SSH"
  vpc_id      = aws_vpc.routeride.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.client_cidr]
  }

  dynamic "ingress" {
    for_each = var.admin_cidr != "" ? [1] : []
    content {
      description = "Restricted SSH"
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
  associate_public_ip_address = true
  user_data                   = file("${path.module}/user_data.sh")
  user_data_replace_on_change = true

  tags = {
    Name    = "routeride-v1"
    Project = "RouteRide"
    Version = "1.0.0"
  }
}

resource "aws_s3_bucket" "release" {
  bucket = local.release_name
  tags   = { Purpose = "release-artifacts" }
}

resource "aws_s3_bucket" "recovery" {
  bucket = local.recovery_name
  tags   = { Purpose = "recovery" }
}

resource "aws_s3_bucket" "evidence" {
  bucket = local.evidence_name
  tags   = { Purpose = "evidence" }
}

resource "aws_s3_bucket_public_access_block" "release" {
  bucket                  = aws_s3_bucket.release.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "recovery" {
  bucket                  = aws_s3_bucket.recovery.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "evidence" {
  bucket                  = aws_s3_bucket.evidence.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "release" {
  bucket = aws_s3_bucket.release.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_versioning" "recovery" {
  bucket = aws_s3_bucket.recovery.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_versioning" "evidence" {
  bucket = aws_s3_bucket.evidence.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "release" {
  bucket = aws_s3_bucket.release.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "recovery" {
  bucket = aws_s3_bucket.recovery.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "evidence" {
  bucket = aws_s3_bucket.evidence.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}
