provider "aws" {
  region = "us-east-1"
}

# --- 1. DATA LOOKUP (Flexible Version) ---
data "aws_vpc" "cafe_vpc" {
  filter {
    name   = "tag:Name"
    # This matches "MomPopCafeVPC", "Cafe VPC", or "Mom Pop Cafe VPC"
    values = ["*MomPopCafe*", "*Cafe VPC*", "*vpc*"] 
  }
}

data "aws_subnet" "public_subnet" {
  # We filter by VPC ID first to make it more accurate
  vpc_id = data.aws_vpc.cafe_vpc.id
  filter {
    name   = "tag:Name"
    # This matches "Public Subnet 1" or "MomPopCafe Public Subnet"
    values = ["*Public*", "*Subnet 1*"]
  }
}

# --- 2. PRIVATE NETWORKING FOR RDS ---
resource "aws_subnet" "rds_p1" {
  vpc_id            = data.aws_vpc.cafe_vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "RDS-Private-1" }
}

resource "aws_subnet" "rds_p2" {
  vpc_id            = data.aws_vpc.cafe_vpc.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "us-east-1b"
  tags              = { Name = "RDS-Private-2" }
}

resource "aws_db_subnet_group" "cafe_db_group" {
  name       = "cafe-db-group"
  subnet_ids = [aws_subnet.rds_p1.id, aws_subnet.rds_p2.id]
}

# --- 3. SECURITY GROUP ---
resource "aws_security_group" "rds_sg" {
  name   = "Cafe-RDS-SG"
  vpc_id = data.aws_vpc.cafe_vpc.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [data.aws_subnet.public_subnet.cidr_block]
  }
}

# --- 4. THE RDS INSTANCE ---
resource "aws_db_instance" "cafe_db" {
  allocated_storage    = 20
  engine               = "mariadb"
  engine_version       = "10.5"
  instance_class       = "db.t3.micro"
  db_name              = "cafedb"
  username             = "admin"
  password             = "CafePassword123"
  db_subnet_group_name = aws_db_subnet_group.cafe_db_group.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  skip_final_snapshot  = true
}

output "rds_endpoint" {
  value = aws_db_instance.cafe_db.address
}