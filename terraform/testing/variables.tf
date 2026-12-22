# The QUESTIONS. Answers live in terraform.tfvars (different per environment).

variable "environment" {
  description = "testing, staging or prod."
  type        = string
}

variable "aws_region" {
  type    = string
  default = "eu-west-2"
}

variable "domain_name" {
  description = "Domain in Route 53 that has the wildcard certificate."
  type        = string
}

variable "hostname" {
  description = "Subdomain for this environment, e.g. testing -> testing.<domain>."
  type        = string
}

variable "vpc_cidr" {
  description = "IP range for this environment's VPC. Must not overlap other environments."
  type        = string
}

variable "app_port" {
  description = "Port WordPress (nginx) listens on. Shared by the firewall, load balancer and server."
  type        = number
}

variable "instance_type" {
  description = "WordPress server size."
  type        = string
}

variable "db_instance_class" {
  description = "Database size."
  type        = string
}

variable "db_multi_az" {
  type = bool
}

variable "db_backup_retention_days" {
  type = number
}

variable "db_deletion_protection" {
  type = bool
}

variable "db_skip_final_snapshot" {
  type = bool
}
