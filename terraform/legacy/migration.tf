# MIGRATION PLUMBING (old office -> AWS testing)
#
#   Database: AWS pulls it from the old MariaDB THROUGH THE VPN (port 3306, AWS addresses only).
#   Pictures: the old server uploads a tarball to a private, encrypted S3 bucket;
#             the testing server downloads it.

locals {
  testing_vpc_cidr      = "10.10.0.0/16"
  testing_app_role_name = "migrationent-testing-app-role" # made by terraform/testing
}

# ---------- Database door: open ONLY to AWS testing, and only over the VPN ----------
resource "aws_vpc_security_group_ingress_rule" "server_mysql_from_aws" {
  security_group_id = aws_security_group.server.id
  cidr_ipv4         = local.testing_vpc_cidr
  ip_protocol       = "tcp"
  from_port         = 3306
  to_port           = 3306
  description       = "MariaDB, for the migration, from the testing VPC over the VPN"
}

# ---------- Migration bucket ----------
resource "aws_s3_bucket" "migration" {
  bucket        = "${local.name_prefix}-migration-${data.aws_caller_identity.current.account_id}"
  force_destroy = true # only temporary migration files live here
}

resource "aws_s3_bucket_ownership_controls" "migration" {
  bucket = aws_s3_bucket.migration.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "migration" {
  bucket = aws_s3_bucket.migration.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

# Encrypted with KMS (the AWS-managed S3 key).
resource "aws_s3_bucket_server_side_encryption_configuration" "migration" {
  bucket = aws_s3_bucket.migration.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "migration" {
  bucket = aws_s3_bucket.migration.id

  rule {
    id     = "delete-after-7-days"
    status = "Enabled"

    filter {}

    expiration {
      days = 7
    }
  }
}

# Who may touch the bucket: HTTPS only, and the testing server may READ.
data "aws_iam_policy_document" "migration_bucket" {
  statement {
    sid       = "HttpsOnly"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.migration.arn, "${aws_s3_bucket.migration.arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }

  statement {
    sid       = "TestingServerReads"
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = [aws_s3_bucket.migration.arn, "${aws_s3_bucket.migration.arn}/*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${local.testing_app_role_name}"]
    }
  }
}

resource "aws_s3_bucket_policy" "migration" {
  bucket = aws_s3_bucket.migration.id
  policy = data.aws_iam_policy_document.migration_bucket.json

  depends_on = [aws_s3_bucket_public_access_block.migration]
}

# The old server may WRITE to the bucket.
data "aws_iam_policy_document" "server_writes_migration" {
  statement {
    actions   = ["s3:PutObject", "s3:GetObject"]
    resources = ["${aws_s3_bucket.migration.arn}/*"]
  }
}

resource "aws_iam_role_policy" "server_writes_migration" {
  name   = "migration-bucket-write"
  role   = aws_iam_role.server.id
  policy = data.aws_iam_policy_document.server_writes_migration.json
}
