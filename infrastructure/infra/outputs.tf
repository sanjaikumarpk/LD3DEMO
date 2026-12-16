output "aws_region" {
  value = var.aws_region
}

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

output "vpc_id" {
  value = aws_vpc.routeride.id
}

output "subnet_id" {
  value = aws_subnet.public.id
}

output "security_group_id" {
  value = aws_security_group.routeride.id
}

output "ec2_instance_profile" {
  value = aws_iam_instance_profile.ec2_profile.name
}

output "github_role_arn" {
  value = aws_iam_role.github_actions.arn
}

