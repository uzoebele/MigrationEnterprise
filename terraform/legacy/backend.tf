# The fake old server's state: same shared bucket, its own shelf (key).
terraform {
  backend "s3" {
    bucket       = "migrationent-tfstate-669977209932-eu-west-2"
    key          = "legacy/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    kms_key_id   = "arn:aws:kms:eu-west-2:669977209932:key/9ffb2702-d584-4f73-b975-29151ed2d044"
    use_lockfile = true
  }
}
