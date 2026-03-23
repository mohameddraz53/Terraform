#############################################
# 1. PROVIDER CONFIGURATION
#############################################
provider "aws" {
  region = "us-east-1" 
}

#############################################
# 2. VPC & INTERNET GATEWAY
#############################################
resource "aws_vpc" "cafe_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "Cafe VPC"
  }
}

resource "aws_internet_gateway" "cafe_igw" {
  vpc_id = aws_vpc.cafe_vpc.id

  tags = {
    Name = "Cafe IGW"
  }
}

#############################################
# 3. SUBNETS (Public and Private)
#############################################
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.cafe_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"

  tags = {
    Name = "Public Subnet"
  }
}

resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.cafe_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "Private Subnet"
  }
}

#############################################
# 4. ROUTING
#############################################
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.cafe_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.cafe_igw.id
  }

  tags = {
    Name = "Public Route Table"
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# Private Route Table (Best practice to keep it isolated)
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.cafe_vpc.id

  tags = {
    Name = "Private Route Table"
  }
}

resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_rt.id
}

#############################################
# 5. SECURITY GROUP
#############################################
resource "aws_security_group" "cafe_sg" {
  name        = "CafeSG"
  description = "Allow HTTP and SSH"
  vpc_id      = aws_vpc.cafe_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Cafe Security Group"
  }
}

#############################################
# 6. OUTPUTS
#############################################
output "vpc_id" {
  value = aws_vpc.cafe_vpc.id
}

output "public_subnet_id" {
  value = aws_subnet.public_subnet.id
}