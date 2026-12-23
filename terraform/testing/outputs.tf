output "website_url" {
  description = "Open this in a browser (WordPress appears after Ansible runs)."
  value       = "https://${module.load_balancer.site_hostname}"
}

output "instance_id" {
  description = "Connect with: aws ssm start-session --target <id>"
  value       = module.app_server.instance_id
}

output "db_endpoint" {
  value = module.database.endpoint
}

output "db_secret_arn" {
  description = "Where the DB admin password lives (Secrets Manager, rotates every 7 days)."
  value       = module.database.master_user_secret_arn
}

output "db_app_secret_name" {
  description = "Where the WordPress DB user's password lives."
  value       = module.database.app_secret_name
}

output "ansible_bucket" {
  value = module.app_server.ansible_bucket
}
