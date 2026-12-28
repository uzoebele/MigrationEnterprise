output "instance_id" {
  value = aws_instance.server.id
}

output "router_instance_id" {
  value = aws_instance.router.id
}

output "router_public_ip" {
  description = "Type this into the console as the Customer Gateway IP."
  value       = aws_eip.router.public_ip
}

output "ansible_bucket" {
  value = aws_s3_bucket.ansible.bucket
}
