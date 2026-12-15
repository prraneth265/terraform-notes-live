resource "aws_vpc" "notebook_vpc" {
  # checkov:skip=CKV2_AWS_11: "Ensure VPC flow logging is enabled in all VPCs"
  cidr_block           = var.vpccidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "note_vpc"
  }
}
resource "aws_default_security_group" "vpc_sec" {

  vpc_id = aws_vpc.notebook_vpc.id
  tags = {
    Name = "default-sg"
  }
}

resource "aws_internet_gateway" "myig" {
  vpc_id = aws_vpc.notebook_vpc.id

  tags = {
    Name = "note-ig"
  }
}


resource "aws_subnet" "public" {
  count = length(var.publicsubnet)

  vpc_id                  = aws_vpc.notebook_vpc.id
  cidr_block              = var.publicsubnet[count.index]
  availability_zone       = var.az[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "public-${var.az[count.index]}"
  }
}


resource "aws_subnet" "private" {
  count = length(var.privatesubnet)

  vpc_id            = aws_vpc.notebook_vpc.id
  cidr_block        = var.privatesubnet[count.index]
  availability_zone = var.az[count.index]

  tags = {
    Name = "private-${var.az[count.index]}"
  }
}
locals {
  nat_count = var.single_nat ? 1 : length(var.az)
}

resource "aws_eip" "nat" {
  count  = local.nat_count
  domain = "vpc"

  tags = {
    Name = "nat-eip-${count.index}"
  }
}

resource "aws_nat_gateway" "nat" {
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
  vpc_id = aws_vpc.notebook_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "private-rt"
  }
}

resource "aws_route_table_association" "private" {
  count          = length(var.privatesubnet)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "public" {
  count          = length(var.publicsubnet)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}