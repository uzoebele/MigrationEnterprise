output "instance_id" {
  description = "Use with: aws ssm start-session --target <id>"
  value       = aws_instance.app.id
}

output "role_name" {
  description = "IAM role of the server (Ansible will add S3 access to it later)."
  value       = aws_iam_role.app.name
}
