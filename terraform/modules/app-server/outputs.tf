output "instance_id" {
  description = "Use with: aws ssm start-session --target <id>"
  value       = aws_instance.app.id
}

output "instance_profile_name" {
  value = aws_iam_instance_profile.app.name
}

output "role_name" {
  value = aws_iam_role.app.name
}

output "ansible_bucket" {
  description = "Private bucket Ansible uses to move files over SSM."
  value       = aws_s3_bucket.ansible.id
}
