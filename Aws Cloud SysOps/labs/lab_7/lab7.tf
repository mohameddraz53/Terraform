provider "aws" {
  region = "us-east-1"
}

############################
# VPC
############################

resource "aws_vpc" "lab_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "LabVPC"
  }
}

############################
# Subnets
############################

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.lab_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "PublicSubnet"
  }
}

resource "aws_subnet" "private_subnet" {
  vpc_id     = aws_vpc.lab_vpc.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name = "PrivateSubnet"
  }
}

############################
# Internet Gateway
############################

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.lab_vpc.id
}

############################
# Route Table
############################

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.lab_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

############################
# Security Group
############################

resource "aws_security_group" "ssh_sg" {
  name   = "ssh-access"
  vpc_id = aws_vpc.lab_vpc.id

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
}

############################
# Command Host Instance
############################

resource "aws_instance" "command_host" {

  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  subnet_id = aws_subnet.public_subnet.id

  vpc_security_group_ids = [aws_security_group.ssh_sg.id]

  tags = {
    Name    = "CommandHost"
    Project = "ERPSystem"
    Role    = "CLIHost"
  }

  user_data = <<EOF
#!/bin/bash
yum update -y
yum install awscli -y
EOF
}

############################
# Development Instances
############################

resource "aws_instance" "dev_instances" {

  count = 2

  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  subnet_id = aws_subnet.private_subnet.id

  vpc_security_group_ids = [aws_security_group.ssh_sg.id]

  tags = {
    Name        = "DevInstance-${count.index}"
    Project     = "ERPSystem"
    Environment = "development"
    Version     = "1.0"
  }
}

############################
# Production Instances
############################

resource "aws_instance" "prod_instances" {

  count = 2

  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  subnet_id = aws_subnet.private_subnet.id

  vpc_security_group_ids = [aws_security_group.ssh_sg.id]

  tags = {
    Name        = "ProdInstance-${count.index}"
    Project     = "ERPSystem"
    Environment = "production"
    Version     = "1.0"
  }
}