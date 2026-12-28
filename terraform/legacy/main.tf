# LEGACY = a fake "old company server" that we migrate FROM in Phase 4.
#
# Real life: one old box running WordPress AND MySQL together.
# Here:      one EC2 in its own small network, reachable only through SSM.
#
# Kept cheap on purpose: no NAT, no load balancer, no RDS.
# The server gets a public IP only so it can reach the internet (to install
# packages and talk to SSM). Its firewall lets NOTHING in.

locals {
  name_prefix = "migrationent-legacy"
}

data "aws_caller_identity" "current" {}

# ---------- Network: 1 VPC, 1 public subnet, internet gateway ----------
resource "aws_vpc" "this" {
  cidr_block           = "10.99.0.0/16" # different from testing (10.10) so they never clash
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${local.name_prefix}-vpc" }
}

resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${local.name_prefix}-default-sg-locked" }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${local.name_prefix}-igw" }
}

resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.99.1.0/24"
  availability_zone = "eu-west-2a"

  tags = { Name = "${local.name_prefix}-public" }
}

# Routes are separate aws_route resources (never inline "route {}" blocks):
# mixing the two styles makes Terraform delete the routes it can't see.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${local.name_prefix}-public-rt" }
}

resource "aws_route" "internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# ---------- Firewall: nothing in, everything out ----------
resource "aws_security_group" "server" {
  name        = "${local.name_prefix}-server-sg"
  description = "Legacy server: no inbound, outbound only"
  vpc_id      = aws_vpc.this.id

  tags = { Name = "${local.name_prefix}-server-sg" }
}

resource "aws_vpc_security_group_egress_rule" "server_all_out" {
  security_group_id = aws_security_group.server.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Packages, SSM, S3"
}

# ---------- IAM: SSM access + the Ansible transfer bucket ----------
data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "server" {
  name               = "${local.name_prefix}-server-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.server.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "server" {
  name = "${local.name_prefix}-server-profile"
  role = aws_iam_role.server.name
}

# Ansible over SSM needs a bucket to pass files through (same idea as testing).
resource "aws_s3_bucket" "ansible" {
  bucket        = "${local.name_prefix}-ansible-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_ownership_controls" "ansible" {
  bucket = aws_s3_bucket.ansible.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "ansible" {
  bucket = aws_s3_bucket.ansible.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "ansible" {
  bucket = aws_s3_bucket.ansible.id

  rule {
    id     = "delete-after-1-day"
    status = "Enabled"

    filter {}

    expiration {
      days = 1
    }
  }
}

data "aws_iam_policy_document" "ansible_bucket" {
  statement {
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.ansible.arn}/*"]
  }

  statement {
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.ansible.arn]
  }
}

resource "aws_iam_role_policy" "ansible_bucket" {
  name   = "ansible-transfer-bucket"
  role   = aws_iam_role.server.id
  policy = data.aws_iam_policy_document.ansible_bucket.json
}

# ---------- The old server ----------
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "server" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = "t3.small" # WordPress + database on one box needs a bit more memory
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.server.id]
  iam_instance_profile        = aws_iam_instance_profile.server.name
  associate_public_ip_address = true # only for going OUT; the firewall blocks everything coming in

  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 10
    encrypted   = true
  }

  tags = { Name = "${local.name_prefix}-wordpress" } # Ansible finds the old server by this tag

  lifecycle {
    ignore_changes = [ami]
  }
}
