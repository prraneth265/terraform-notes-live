module "vpc" {
  source = "../../modules/vpc"

  vpccidr       = var.vpccidr
  az            = var.az
  publicsubnet  = var.publicsubnet
  privatesubnet = var.privatesubnet
}