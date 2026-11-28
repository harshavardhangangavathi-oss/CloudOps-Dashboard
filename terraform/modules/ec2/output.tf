output "instance_id" {
  description = "Application EC2 instance ID"
  value       = aws_instance.app.id
}

output "public_ip" {
  description = "Application EC2 public IP"
  value       = aws_instance.app.public_ip
}

output "public_dns" {
  description = "Application EC2 public DNS"
  value       = aws_instance.app.public_dns
}