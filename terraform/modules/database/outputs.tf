output "endpoint" {
  description = "Hostname WordPress connects to."
  value       = aws_db_instance.this.address
}

output "app_secret_name" {
  description = "Secrets Manager secret with the WordPress DB user's login."
  value       = aws_secretsmanager_secret.app.name
}

output "master_user_secret_arn" {
  description = "Secrets Manager secret holding the DB admin password."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
