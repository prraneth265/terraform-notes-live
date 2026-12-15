output "vpc_id" {
  value = aws_vpc.notebook_vpc.id
}


output "igname" {
  value = aws_internet_gateway.myig.id
}


output "publicsubnet" {
  value = aws_subnet.public[*].id
}

output "privatesubnet" {
  value = aws_subnet.private[*].id
}

output "eip" {
  value = aws_eip.nat.public_ip
}

output "nat" {
  value = aws_nat_gateway.nat.id
}


output "private_route_table_ids" {
  description = "private route table IDS"
  value       = [aws_route_table.private.id]
}

output "public_route_table_ids" {
  description = "public route table IDS"
  value       = [aws_route_table.public.id]
}