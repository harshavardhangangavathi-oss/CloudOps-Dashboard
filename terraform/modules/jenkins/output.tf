output "security_group_id" {
  value = aws_security_group.jenkins.id
}

output "instance_profile_name" {
  value = aws_iam_instance_profile.jenkins.name
}

output "iam_role_name" {
  value = aws_iam_role.jenkins.name
}

output "jenkins_instance_id" {
  value = aws_instance.jenkins.id
}

output "jenkins_public_ip" {
  value = aws_instance.jenkins.public_ip
}