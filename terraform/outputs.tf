
output "managed_instance_id" {
  value = aws_instance.managed.id
}

output "managed_public_ip" {
  value = aws_instance.managed.public_ip
}

output "managed_private_ip" {
  value = aws_instance.managed.private_ip
}

output "managed_security_group_id" {
  value = aws_security_group.managed_sg.id
}

output "backend_ecr_url" {
  value = aws_ecr_repository.backend.repository_url
}
