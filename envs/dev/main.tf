module "vpc" {
  source = "../../modules/vpc"

  vpccidr            = var.vpccidr
  az                 = var.az
  publicsubnet       = var.publicsubnet
  privatesubnet      = var.privatesubnet
  single_nat         = var.single_nat
  enable_s3_endpoint = var.enable_s3_endpoint
}