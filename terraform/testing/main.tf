# Testing environment = 5 building blocks, one file each:
#
#   network.tf          VPC, subnets, NAT
#   security-groups.tf  firewalls
#   load-balancer.tf    the front door (ALB)
#   app-server.tf       WordPress EC2
#   database.tf         MySQL RDS
#
#   internet -> ALB (public) -> WordPress EC2 (private app) -> MySQL RDS (private db)

locals {
  name_prefix = "migrationent-${var.environment}" # -> migrationent-testing
}
