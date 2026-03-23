provider "aws" {
  region = "us-east-1"
}
# Networking
resource "aws_vpc" "cafe_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags = { Name = "Cafe VPC" }
}

resource "aws_internet_gateway" "cafe_igw" {
  vpc_id = aws_vpc.cafe_vpc.id
}

resource "aws_subnet" "public_subnet" {
  vpc_id            = aws_vpc.cafe_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.cafe_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.cafe_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.cafe_igw.id
  }
}

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# Database

resource "aws_db_subnet_group" "cafe_db_group" {
  name       = "cafe-db-subnets"
  subnet_ids = [aws_subnet.private_subnet.id, "ADD_A_SECOND_SUBNET_ID"]
}

resource "aws_security_group" "rds_sg" {
  name   = "RDS-SG"
  vpc_id = aws_vpc.cafe_vpc.id
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.0.1.0/24"] # Traffic from Public Subnet
  }
}

resource "aws_db_instance" "cafe_db" {
  allocated_storage    = 20
  engine               = "mysql"
  instance_class       = "db.t3.micro"
  db_name              = "cafe"
  username             = "admin"
  password             = "cafeadmin123"
  db_subnet_group_name = aws_db_subnet_group.cafe_db_group.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  skip_final_snapshot  = true
}

# Output

output "rds_endpoint" {
  value = aws_db_instance.cafe_db.endpoint
}

output "vpc_id" {
  value = aws_vpc.cafe_vpc.id
}