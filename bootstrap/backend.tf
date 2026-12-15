terraform {
  backend "s3" {
    bucket       = "pranitthtf"
    key          = "notes/bootstrap/terraform.tfstate"
    region       = "ap-southeast-2"
    use_lockfile = true
    encrypt      = true
  }
}