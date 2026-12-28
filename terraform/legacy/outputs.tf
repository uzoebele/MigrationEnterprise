output "instance_id" {
  value = aws_instance.server.id
}

output "router_instance_id" {
  value = aws_instance.router.id
}

output "router_public_ip" {
  description = "Type this into the console as the Customer Gateway IP."
  value       = aws_eip.router.public_ip
}

output "migration_bucket" {
  value = aws_s3_bucket.migration.bucket
}

output "wordpress_secret_name" {
  value = aws_secretsmanager_secret.wordpress.name
}

output "ansible_bucket" {
  value = aws_s3_bucket.ansible.bucket
}
