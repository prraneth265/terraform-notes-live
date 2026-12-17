output "vpc_id" {
  value = module.vpc.vpc_id
}


output "igname" {
  value = module.vpc.igname
}


output "publicsubnet" {
  value = module.vpc.publicsubnet
}

output "privatesubnet" {
  value = module.vpc.privatesubnet
}

output "eip" {
  value = module.vpc.eip
}

output "nat" {
  value = module.vpc.nat
}


output "private_route_table_ids" {
  description = "private route table IDS"
  value       = module.vpc.private_route_table_ids
}
output "alb_sg" {
  value = module.sg.alb_sg
}

output "ec2_sg" {
  value = module.sg.ec2_sg
}

