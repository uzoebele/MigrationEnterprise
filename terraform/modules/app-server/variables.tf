variable "name_prefix" {
  type = string
}

variable "instance_type" {
  description = "EC2 size, e.g. t3.micro."
  type        = string
}

variable "subnet_id" {
  description = "Private app subnet to launch into."
  type        = string
}

variable "security_group_id" {
  type = string
}

variable "target_group_arn" {
  description = "ALB target group to register the server with."
  type        = string
}

variable "app_port" {
  type    = number
  default = 80
}

variable "root_volume_size" {
  description = "Disk size in GB."
  type        = number
  default     = 20
}
