terraform {
  backend "s3" {
    bucket       = "pranitthtf"
    key          = "notes/prod/terraform.tfstate"
    region       = "ap-southeast-2"
    use_lockfile = true
    encrypt      = true
  }
}