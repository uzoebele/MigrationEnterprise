module "load_balancer" {
  source = "../modules/load-balancer"

  name_prefix           = local.name_prefix
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.security_groups.alb_security_group_id
  app_port              = var.app_port

  certificate_arn = data.aws_acm_certificate.wildcard.arn
  zone_id         = data.aws_route53_zone.main.zone_id
  record_name     = "${var.hostname}.${var.domain_name}" # -> testing.migrationent-lab.click
}
