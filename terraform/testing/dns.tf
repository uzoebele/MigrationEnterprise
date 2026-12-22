# These already exist (made outside this project), so we only LOOK them up.

data "aws_route53_zone" "main" {
  name         = var.domain_name
  private_zone = false
}

data "aws_acm_certificate" "wildcard" {
  domain   = "*.${var.domain_name}"
  statuses = ["ISSUED"]
}
