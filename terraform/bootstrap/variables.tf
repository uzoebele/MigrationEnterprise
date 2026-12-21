variable "project_name" {
  description = "Short lowercase name used in resource names."
  type        = string
  default     = "migrationent"
}

variable "aws_region" {
  description = "AWS region for the state bucket."
  type        = string
  default     = "eu-west-2"
}

variable "noncurrent_version_days" {
  description = "Days to keep old state versions before S3 deletes them."
  type        = number
  default     = 90
}
