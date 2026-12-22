module "app_server" {
  source = "../modules/app-server"

  name_prefix       = local.name_prefix
  instance_type     = var.instance_type
  subnet_id         = module.network.app_subnet_ids[0]
  security_group_id = module.security_groups.app_security_group_id
  target_group_arn  = module.load_balancer.target_group_arn
  app_port          = var.app_port
}
