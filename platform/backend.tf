terraform {
  backend "s3" {
    bucket       = "mastercode-tfstate-503716191272"
    key          = "platform/terraform.tfstate"
    region       = "eu-west-3"
    encrypt      = true
    use_lockfile = true
  }
}
