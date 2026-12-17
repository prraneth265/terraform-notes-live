module "vpc" {
  source = "../../modules/vpc"

  vpccidr            = var.vpccidr
  az                 = var.az
  publicsubnet       = var.publicsubnet
  privatesubnet      = var.privatesubnet
  single_nat         = var.single_nat
  enable_s3_endpoint = var.enable_s3_endpoint
}

module "sg" {
  source   = "../../modules/sg"
  vpc_id   = module.vpc.vpc_id
  app_port = var.app_port
  http     = var.http
  https    = var.https
}