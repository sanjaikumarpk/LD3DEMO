output "release_bucket_name" {
  value = aws_s3_bucket.purpose["release"].id
}

output "recovery_bucket_name" {
  value = aws_s3_bucket.purpose["recovery"].id
}

output "evidence_bucket_name" {
  value = aws_s3_bucket.purpose["evidence"].id
}