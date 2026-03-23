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
# Public Subnet
############################

resource "aws_subnet" "public_subnet" {

  vpc_id = aws_vpc.lab_vpc.id
  cidr_block = "10.0.1.0/24"

  map_public_ip_on_launch = true

  tags = {
    Name = "PublicSubnet"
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

  tags = {
    Name = "PublicRouteTable"
  }
}

resource "aws_route_table_association" "public_assoc" {

  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

############################
# Security Group
############################

resource "aws_security_group" "app_sg" {

  name        = "AppSecurityGroup"
  description = "Enable SSH access"
  vpc_id      = aws_vpc.lab_vpc.id

  ingress {
    description = "SSH"

    from_port = 22
    to_port   = 22

    protocol = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {

    from_port = 0
    to_port   = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "AppSecurityGroup"
  }
}

############################
# S3 Bucket
############################

resource "aws_s3_bucket" "lab_bucket" {

  bucket_prefix = "lab8-bucket-"

  tags = {
    Name = "LabBucket"
  }
}

############################
# Latest Amazon Linux AMI
############################

data "aws_ami" "amazon_linux" {

  most_recent = true

  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

############################
# EC2 Instance
############################

resource "aws_instance" "app_server" {

  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  subnet_id = aws_subnet.public_subnet.id

  vpc_security_group_ids = [
    aws_security_group.app_sg.id
  ]

  tags = {
    Name = "AppServer"
  }
}

############################
# Outputs
############################

output "security_group_id" {

  description = "Security Group ID"

  value = aws_security_group.app_sg.id
}

output "vpc_id" {

  value = aws_vpc.lab_vpc.id
}

output "s3_bucket_name" {

  value = aws_s3_bucket.lab_bucket.bucket
}