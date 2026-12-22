variable "name_prefix" {
  description = "Prefix for resource names, e.g. migrationent-testing."
  type        = string
}

variable "vpc_cidr" {
  description = "IP range for the whole VPC, e.g. 10.10.0.0/16."
  type        = string
}

variable "az_count" {
  description = "How many availability zones to spread subnets across."
  type        = number
  default     = 2
}
