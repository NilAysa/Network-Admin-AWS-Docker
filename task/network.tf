resource "aws_vpc" "armz19372_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  
  tags = {
    Name = "armz19372_vpc"
  }
}

resource "aws_subnet" "armz19372_subnet_private" {
  vpc_id     = aws_vpc.armz19372_vpc.id
  cidr_block = var.private_subnet

  tags = {
    "Name" = "Private_armz19372"
  }
}

resource "aws_subnet" "armz19372_subnet_public" {
  vpc_id                  = aws_vpc.armz19372_vpc.id
  cidr_block              = var.public_subnet
  map_public_ip_on_launch = true
  
  tags = {
    "Name" = "Public_armz19372"
  }
}

resource "aws_internet_gateway" "armz19372_igw" {
  vpc_id = aws_vpc.armz19372_vpc.id
  
  tags = {
    Name = "armz19372_igw"
  }
}

resource "aws_route_table" "armz19372_public_rt" {
  vpc_id = aws_vpc.armz19372_vpc.id
  
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.armz19372_igw.id
  }
  
  tags = {
    Name = "armz19372_public_rt"
  }
}

resource "aws_route_table_association" "armz19372_rt_public_subnet" {
  subnet_id      = aws_subnet.armz19372_subnet_public.id
  route_table_id = aws_route_table.armz19372_public_rt.id
}

resource "aws_eip" "armz19372_eip" {
  vpc = true
  
  tags = {
    Name = "armz19372_eip"
  }
}

resource "aws_nat_gateway" "armz19372_nat_gateway" {
  allocation_id = aws_eip.armz19372_eip.id
  subnet_id     = aws_subnet.armz19372_subnet_public.id
  
  depends_on = [
    aws_internet_gateway.armz19372_igw
  ]
  
  tags = {
    Name = "armz19372_nat_gateway"
  }
}

resource "aws_route_table" "armz19372_private_rt" {
  vpc_id = aws_vpc.armz19372_vpc.id
  
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.armz19372_nat_gateway.id
  }
  
  tags = {
    Name = "armz19372_private_rt"
  }
}

resource "aws_route_table_association" "armz19372_rt_private_subnet" {
  subnet_id      = aws_subnet.armz19372_subnet_private.id
  route_table_id = aws_route_table.armz19372_private_rt.id
}

resource "aws_security_group" "armz19372_security_group" {
  name        = "armz19372_security_group"
  description = "Security group for armz19372 EC2 instance"
  vpc_id      = aws_vpc.armz19372_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = 6 # TCP
    cidr_blocks = [var.user_source_ip]
    description = "Allow SSH ingress"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = 6
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTP ingress"
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = 6
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTPS ingress"
  }

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = -1
    self        = true
    description = "Allow traffic in security group"
  }

  egress {
    from_port   = 80
    to_port     = 80
    protocol    = 6
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTP egress"
  }

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = 6
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTPS egress"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = -1
    self        = true
    description = "Allow traffic in security group"
  }
  
  tags = {
    Name = "armz19372_security_group"
  }
}