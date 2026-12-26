module "database" {
  source = "../modules/database"

  name_prefix           = local.name_prefix
  db_subnet_ids         = module.network.db_subnet_ids
  db_security_group_id  = module.security_groups.db_security_group_id
  instance_class        = var.db_instance_class
  multi_az              = var.db_multi_az
  backup_retention_days = var.db_backup_retention_days
  deletion_protection   = var.db_deletion_protection
  skip_final_snapshot   = var.db_skip_final_snapshot

  secret_recovery_window_days = 0 # testing: rebuild anytime without "secret scheduled for deletion" errors
}
