variable "aws_region" {
  type        = string
  description = "Approved AWS region."
  default     = "ap-south-1"
}

variable "account_id" {
  type        = string
  description = "Expected 12-digit AWS account ID."

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must contain exactly 12 digits."
  }
}

variable "bucket_prefix" {
  type        = string
  description = "Globally unique lowercase prefix used for RouteRide resources."

  validation {
    condition     = can(regex("^[a-z0-9-]{3,30}$", var.bucket_prefix))
    error_message = "bucket_prefix must be 3-30 lowercase letters, numbers, or hyphens."
  }
}

variable "github_repo" {
  type        = string
  description = "GitHub owner/repository identifier."

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repo))
    error_message = "github_repo must be in owner/repository format."
  }
}

variable "instance_type" {
  type        = string
  description = "Approved small EC2 instance type."
  default     = "t3.micro"
}

variable "client_cidr" {
  type        = string
  description = "Approved CIDR allowed to access the website."

  validation {
    condition     = can(cidrnetmask(var.client_cidr))
    error_message = "client_cidr must be a valid CIDR, for example 203.0.113.10/32."
  }
}

variable "ami_id" {
  type        = string
  description = "Approved Amazon Linux 2023 AMI ID for the selected region."
}

variable "key_name" {
  type        = string
  default     = null
  description = "Optional existing EC2 key pair name."
}

variable "admin_cidr" {
  type        = string
  default     = ""
  description = "Optional approved CIDR allowed to access SSH."
}

variable "github_oidc_subject" {
  type        = string
  default     = "repo:sanjaikumarpk/LD3DEMO:ref:refs/heads/main"
  description = "Exact GitHub Actions OIDC subject allowed to assume the deploy role."
}

variable "create_github_oidc" {
  type        = bool
  default     = false
  description = "Create the GitHub OIDC provider instead of using the existing provider."
}
