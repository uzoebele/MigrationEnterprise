# The ANSWERS for testing. No secrets here: the DB password is managed by AWS Secrets Manager.

environment = "testing"
domain_name = "migrationent-lab.click"
hostname    = "testing"      # -> https://testing.migrationent-lab.click
vpc_cidr    = "10.10.0.0/16" # staging will be 10.20, prod 10.30

app_port = 80 # WordPress's door: change it here and all 3 modules follow

instance_type     = "t3.micro"
db_instance_class = "db.t3.micro"

# Testing = cheap and easy to tear down.
db_multi_az              = false
db_backup_retention_days = 1
db_deletion_protection   = false
db_skip_final_snapshot   = true
