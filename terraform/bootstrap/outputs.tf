output "state_bucket_name" {
  description = "S3 bucket that stores Terraform state for every environment."
  value       = aws_s3_bucket.state.id
}

output "state_kms_key_arn" {
  description = "KMS key that encrypts the state files."
  value       = aws_kms_key.state.arn
}

output "state_kms_alias" {
  description = "Friendly name of the KMS key."
  value       = aws_kms_alias.state.name
}
