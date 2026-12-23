# MySQL on RDS, in the database subnets, never public.
#
# Two DB users:
#   wpadmin   = admin. Password created + rotated every 7 days by AWS (Secrets Manager). Never used by the website.
#   wordpress = the website's own user, only allowed into the "wordpress" database. Password below (no rotation).
#               Ansible creates this user inside MySQL.

resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-db-subnets"
  subnet_ids = var.db_subnet_ids

  tags = { Name = "${var.name_prefix}-db-subnets" }
}

resource "aws_db_instance" "this" {
  identifier     = "${var.name_prefix}-db"
  engine         = "mysql"
  engine_version = var.engine_version
  instance_class = var.instance_class

  # Never fall into paid "extended support" when a MySQL version gets old.
  engine_lifecycle_support = "open-source-rds-extended-support-disabled"

  db_name                     = "wordpress"
  username                    = "wpadmin"
  manage_master_user_password = true

  allocated_storage     = 20
  max_allocated_storage = 100 # storage grows automatically up to this
  storage_type          = "gp3"
  storage_encrypted     = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.db_security_group_id]
  publicly_accessible    = false
  multi_az               = var.multi_az

  backup_retention_period = var.backup_retention_days
  copy_tags_to_snapshot   = true
  deletion_protection     = var.deletion_protection

  # testing: skip the final snapshot (no leftovers to clean up). prod: keep it.
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.name_prefix}-db-final"

  tags = { Name = "${var.name_prefix}-db" }
}

# ---------- The website's own DB user ----------
resource "random_password" "app" {
  length  = 32
  special = false # letters + numbers only: no quoting problems in SQL or PHP
}

resource "aws_secretsmanager_secret" "app" {
  name                    = "${var.name_prefix}/wordpress-db"
  description             = "WordPress database user (only has access to the wordpress database)"
  recovery_window_in_days = var.secret_recovery_window_days
}

resource "aws_secretsmanager_secret_version" "app" {
  secret_id     = aws_secretsmanager_secret.app.id
  secret_string = jsonencode({
    username = "wordpress"
    password = random_password.app.result
  })
}
