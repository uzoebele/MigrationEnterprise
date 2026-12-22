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
  description = "Where the DB admin password lives (Secrets Manager)."
  value       = module.database.master_user_secret_arn
}
