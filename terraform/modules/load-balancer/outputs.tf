output "alb_dns_name" {
  description = "Public address of the load balancer."
  value       = aws_lb.this.dns_name
}

output "site_hostname" {
  value = aws_route53_record.site.fqdn
}

output "target_group_arn" {
  value = aws_lb_target_group.app.arn
}
