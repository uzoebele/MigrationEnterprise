# Store this folder's state in the S3 bucket it created.
terraform {
  backend "s3" {
    bucket       = "migrationent-tfstate-669977209932-eu-west-2"
    key          = "bootstrap/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    kms_key_id   = "arn:aws:kms:eu-west-2:669977209932:key/9ffb2702-d584-4f73-b975-29151ed2d044"
    use_lockfile = true
  }
}
