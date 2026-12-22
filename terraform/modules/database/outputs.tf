output "endpoint" {
  description = "Hostname WordPress connects to."
  value       = aws_db_instance.this.address
}

output "master_user_secret_arn" {
  description = "Secrets Manager secret holding the DB admin password."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
