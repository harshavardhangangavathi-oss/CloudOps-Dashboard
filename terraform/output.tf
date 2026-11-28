output "vpc_id" {
  description = "Created VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_id" {
  description = "Created public subnet ID"
  value       = module.vpc.public_subnet_id
}

output "security_group_id" {
  description = "Application security group ID"
  value       = module.security_group.security_group_id
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "ec2_instance_id" {
  value = module.ec2.instance_id
}

output "ec2_public_ip" {
  value = module.ec2.public_ip
}

output "iam_role_name" {
  value = module.iam.iam_role_name
}

output "jenkins_instance_id" {
  value = module.jenkins.jenkins_instance_id
}

output "jenkins_public_ip" {
  value = module.jenkins.jenkins_public_ip
}

output "jenkins_security_group_id" {
  value = module.jenkins.security_group_id
}

output "jenkins_iam_role_name" {
  value = module.jenkins.iam_role_name
}