locals {
  buckets = {
    release  = "routeride-releases-${var.bucket_prefix}"
    recovery = "routeride-recovery-${var.bucket_prefix}"
    evidence = "routeride-evidence-${var.bucket_prefix}"
  }

  purposes = {
    release  = "release-artifacts"
    recovery = "recovery"
    evidence = "evidence"
  }
}

resource "aws_s3_bucket" "purpose" {
  for_each = local.buckets

  bucket = each.value
  tags = {
    Purpose = local.purposes[each.key]
  }
}

resource "aws_s3_bucket_public_access_block" "purpose" {
  for_each = aws_s3_bucket.purpose

  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "purpose" {
  for_each = aws_s3_bucket.purpose

  bucket = each.value.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "purpose" {
  for_each = aws_s3_bucket.purpose

  bucket = each.value.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}