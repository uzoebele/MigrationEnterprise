# Ansible over SSM has no SSH to copy files, so it drops them in this private bucket
# and the server picks them up. Files are deleted after 1 day.

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "ansible" {
  bucket        = "${var.name_prefix}-ansible-${data.aws_caller_identity.current.account_id}"
  force_destroy = true # only temporary files live here, so destroy may empty it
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

# The server may only touch THIS bucket.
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
  role   = aws_iam_role.app.id
  policy = data.aws_iam_policy_document.ansible_bucket.json
}
