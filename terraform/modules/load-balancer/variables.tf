variable "name_prefix" {
  description = "Prefix for resource names (ALB names max 32 characters)."
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  description = "Public subnets for the ALB (at least 2 AZs)."
  type        = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "certificate_arn" {
  description = "ACM certificate for HTTPS."
  type        = string
}

variable "zone_id" {
  description = "Route 53 hosted zone to create the DNS record in."
  type        = string
}

variable "record_name" {
  description = "Full hostname, e.g. testing.migrationent-lab.click."
  type        = string
}

variable "app_port" {
  type    = number
  default = 80
}

variable "health_check_path" {
  type    = string
  default = "/"
}
