module "security_groups" {
  source = "../modules/security-groups"

  name_prefix = local.name_prefix
  vpc_id      = module.network.vpc_id
  app_port    = var.app_port
}
