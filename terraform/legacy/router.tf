# THE OFFICE ROUTER (for the Site-to-Site VPN lab)
#
# In a real company this is a Cisco / Fortinet / Palo Alto box in the server room.
# Here it is a small Ubuntu EC2 running:
#   - strongSwan: the IPsec VPN (2 tunnels to AWS, for redundancy)
#   - FRR:        BGP, so the router and AWS swap routes and fail over automatically
# (Ubuntu, because Amazon Linux 2023 does not ship FRR or strongSwan.)
#
#   legacy server 10.99.1.x --> office router ==[tunnel 1 + tunnel 2]==> AWS VPN --> testing VPC 10.10.x.x
#
# The AWS side of the VPN (customer gateway, virtual private gateway, VPN connection)
# is built BY HAND in the console first, to learn it.

data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

# A fixed public IP: AWS's "customer gateway" must point at an address that never changes.
resource "aws_eip" "router" {
  domain = "vpc"

  tags = { Name = "${local.name_prefix}-router-eip" }
}

resource "aws_eip_association" "router" {
  instance_id   = aws_instance.router.id
  allocation_id = aws_eip.router.id
}

# ---------- Router firewall ----------
resource "aws_security_group" "router" {
  name        = "${local.name_prefix}-router-sg"
  description = "Office router: IPsec in, office traffic in, all out"
  vpc_id      = aws_vpc.this.id

  tags = { Name = "${local.name_prefix}-router-sg" }
}

# IPsec "handshake" (IKE) and the tunnel itself (NAT-traversal).
# Lab shortcut: open to the internet; tighten to the 2 AWS tunnel IPs once the VPN exists.
resource "aws_vpc_security_group_ingress_rule" "router_ike" {
  security_group_id = aws_security_group.router.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "udp"
  from_port         = 500
  to_port           = 500
  description       = "IPsec IKE"
}

resource "aws_vpc_security_group_ingress_rule" "router_natt" {
  security_group_id = aws_security_group.router.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "udp"
  from_port         = 4500
  to_port           = 4500
  description       = "IPsec NAT-traversal"
}

# Office machines send their AWS-bound traffic to the router.
resource "aws_vpc_security_group_ingress_rule" "router_from_office" {
  security_group_id = aws_security_group.router.id
  cidr_ipv4         = aws_vpc.this.cidr_block
  ip_protocol       = "-1"
  description       = "Traffic from office servers to forward into the tunnel"
}

resource "aws_vpc_security_group_egress_rule" "router_all_out" {
  security_group_id = aws_security_group.router.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# ---------- The router ----------
resource "aws_instance" "router" {
  ami                    = data.aws_ssm_parameter.ubuntu.value
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.router.id]
  iam_instance_profile   = aws_iam_instance_profile.server.name # SSM, so we can log in without SSH

  # A router forwards packets that are NOT addressed to itself. AWS drops those by default.
  source_dest_check = false

  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  tags = { Name = "${local.name_prefix}-router" }

  lifecycle {
    ignore_changes = [ami]
  }
}

# ---------- Office routing: "AWS addresses? Go to the router." ----------
resource "aws_route" "to_aws_via_router" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "10.10.0.0/16" # the testing VPC
  network_interface_id   = aws_instance.router.primary_network_interface_id
}

# Let testing servers ping the old server through the tunnel (our test).
resource "aws_vpc_security_group_ingress_rule" "server_ping_from_aws" {
  security_group_id = aws_security_group.server.id
  cidr_ipv4         = "10.10.0.0/16"
  ip_protocol       = "icmp"
  from_port         = -1
  to_port           = -1
  description       = "Ping from testing VPC over the VPN"
}
