variable "name_prefix" {
  type = string
}

variable "db_subnet_ids" {
  type = list(string)
}

variable "db_security_group_id" {
  type = string
}

variable "engine_version" {
  type    = string
  default = "8.4" # 8.0 is past standard support (extra cost)
}

variable "secret_recovery_window_days" {
  description = "Days a deleted secret can be restored. 0 = delete instantly (testing), 7-30 for prod."
  type        = number
  default     = 7
}

variable "instance_class" {
  description = "RDS size, e.g. db.t3.micro."
  type        = string
}

variable "multi_az" {
  description = "Standby copy in a second AZ (prod: true)."
  type        = bool
}

variable "backup_retention_days" {
  type = number
}

variable "deletion_protection" {
  description = "Block deleting the database (prod: true)."
  type        = bool
}

variable "skip_final_snapshot" {
  description = "Skip the backup taken on delete (testing: true, prod: false)."
  type        = bool
}
