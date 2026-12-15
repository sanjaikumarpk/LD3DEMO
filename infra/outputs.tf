output "ec2_instance_id" {
  value = aws_instance.routeride.id
}

output "ec2_public_ip" {
  value = aws_instance.routeride.public_ip
}

output "ec2_public_dns" {
  value = aws_instance.routeride.public_dns
}

output "website_url" {
  value = "http://${aws_instance.routeride.public_dns}"
}

output "aws_region" {
  value = var.aws_region
}

output "vpc_id" {
  value = aws_vpc.routeride.id
}

output "subnet_id" {
  value = aws_subnet.public.id
}

output "security_group_id" {
  value = aws_security_group.routeride.id
}

output "release_bucket_name" {
  value = aws_s3_bucket.release.id
}

output "recovery_bucket_name" {
  value = aws_s3_bucket.recovery.id
}

output "evidence_bucket_name" {
  value = aws_s3_bucket.evidence.id
}
