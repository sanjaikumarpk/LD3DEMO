output "instance_id" {
  value = aws_instance.routeride.id
}

output "public_ip" {
  value = aws_instance.routeride.public_ip
}

output "website_url" {
  value = "http://${aws_instance.routeride.public_ip}"
}

output "release_bucket" {
  value = aws_s3_bucket.release.id
}

output "recovery_bucket" {
  value = aws_s3_bucket.recovery.id
}

output "evidence_bucket" {
  value = aws_s3_bucket.evidence.id
}
