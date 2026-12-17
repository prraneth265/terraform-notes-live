resource "aws_vpc" "notebook_vpc" { # created vpc 
  # checkov:skip=CKV2_AWS_11: "Ensure VPC flow logging is enabled in all VPCs"
  cidr_block           = var.vpccidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "note_vpc"
  }
}
resource "aws_default_security_group" "vpc_sec" {
  # default sg for vpc 
  vpc_id = aws_vpc.notebook_vpc.id
  tags = {
    Name = "default-sg"
  }
}

resource "aws_internet_gateway" "myig" {
  # creating ig and attached to vpc
  vpc_id = aws_vpc.notebook_vpc.id

  tags = {
    Name = "note-ig"
  }
}


resource "aws_subnet" "public" {
  count = length(var.publicsubnet) # input pulic subnet count 

  vpc_id                  = aws_vpc.notebook_vpc.id       #attaching to vpc 
  cidr_block              = var.publicsubnet[count.index] # if subnets was 2 then the count 0 and 1 
  availability_zone       = var.az[count.index]           # if az was 2 subnet 1 will be deployed in az1 and subnet2 in az2
  map_public_ip_on_launch = true

  tags = {
    Name = "public-${var.az[count.index]}" # here tags of subnet 1 is public azname1 / 2 
  }
}


resource "aws_subnet" "private" {
  count = length(var.privatesubnet) # counting private subnets length throug vraiable 

  vpc_id            = aws_vpc.notebook_vpc.id        # attaching to vpc 
  cidr_block        = var.privatesubnet[count.index] # if subnet was 2 it was 0 and 1 both will create
  availability_zone = var.az[count.index]            # in az1 and az2 one az one subnet 

  tags = {
    Name = "private-${var.az[count.index]}"
  }
}
locals {
  # nat_count = how many NATs (and EIPs, private route tables).
  nat_count = var.single_nat ? 1 : length(var.az)
}





resource "aws_eip" "nat" { # creating eip for nat 1 or 2 depens on nat_count
  count  = local.nat_count # taking from input from local.nat_count 
  domain = "vpc"

  tags = {
    Name = "nat-eip-${count.index}"
  }
}

resource "aws_nat_gateway" "nat" { # creating nat and deplying it in public subnets if it was 2 or 1 az 
  count         = local.nat_count
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
  tags = {
    Name = "nat-gw"
  }

  depends_on = [aws_internet_gateway.myig]
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.notebook_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myig.id
  }

  tags = {
    Name = "public-rt"
  }
}

resource "aws_route_table" "private" {
  count  = local.nat_count # false 1 
  vpc_id = aws_vpc.notebook_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat[count.index].id # only 1 nat so private route connected to nat 
  }

  tags = {
    Name = "private-rt-${count.index}"
  }
}

resource "aws_route_table_association" "private" {    # subnet assocation
  count          = length(var.privatesubnet)          #  if we hahve priavte 2 it was 0 and 1 
  subnet_id      = aws_subnet.private[count.index].id # 2 private 1a and private 1b
  route_table_id = aws_route_table.private[var.single_nat ? 0 : count.index].id
  # both private subnets associate; single_nat true = both use RT 0, false = subnet i uses RT i
}

resource "aws_route_table_association" "public" {
  count          = length(var.publicsubnet)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

data "aws_region" "current" {}

resource "aws_vpc_endpoint" "s3_gateway" {
  count             = var.enable_s3_endpoint ? 1 : 0
  vpc_id            = aws_vpc.notebook_vpc.id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type = "Gateway"

  # Automatically adds the S3 prefix list route to these route tables
  route_table_ids = aws_route_table.private[*].id

  tags = {
    Name = "s3-gateway-endpoint"
  }
}