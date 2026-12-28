# Passwords for the OLD WordPress site (its local MariaDB user + its WordPress admin).
# Generated here, stored in Secrets Manager. Ansible reads them at run time;
# they are never typed by hand or written to git.

resource "random_password" "db" {
  length  = 32
  special = false # avoids quoting problems in SQL and shell
}

resource "random_password" "admin" {
  length  = 24
  special = false
}

# Read-only DB user that AWS uses to copy the database over the VPN during the migration.
resource "random_password" "migrator" {
  length  = 32
  special = false
}

resource "aws_secretsmanager_secret" "wordpress" {
  name                    = "${local.name_prefix}/wordpress" # migrationent-legacy/wordpress
  description             = "Legacy WordPress: local DB user + WordPress admin"
  recovery_window_in_days = 0 # lab: delete at once on destroy, so the name can be reused
}

resource "aws_secretsmanager_secret_version" "wordpress" {
  secret_id = aws_secretsmanager_secret.wordpress.id
  secret_string = jsonencode({
    db_user           = "wordpress"
    db_password       = random_password.db.result
    admin_user        = "legacyadmin"
    admin_password    = random_password.admin.result
    migrator_user     = "migrator"
    migrator_password = random_password.migrator.result
  })
}
