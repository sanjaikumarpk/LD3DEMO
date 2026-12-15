variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "key_name" {
  type        = string
  default     = null
  description = "Optional existing EC2 key pair name"
}

variable "allowed_cidr" {
  type        = string
  default     = "0.0.0.0/0"
  description = "Public HTTP CIDR; restrict in approved deployments"
}

variable "admin_cidr" {
  type        = string
  default     = ""
  description = "Optional approved SSH source CIDR"
}

variable "bucket_suffix" {
  type        = string
  description = "Unique suffix for private RouteRide bucket names"
}

variable "release_bucket_name" {
  type    = string
  default = null
}

variable "recovery_bucket_name" {
  type    = string
  default = null
}

variable "evidence_bucket_name" {
  type    = string
  default = null
}

variable "ami_id" {
  type        = string
  description = "Approved Amazon Linux AMI ID for the selected region"
}
