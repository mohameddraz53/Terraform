# --- HEAD COMMENT: LAB 5 - RELATIONAL DATABASE SERVICE (RDS) ---
# This script automates the creation of an RDS MySQL Multi-AZ instance,
# associated subnet groups, and security groups that permit access 
# specifically from an existing web tier.

provider "aws" {
  region = "us-east-1"
}

# --- TASK 1: DATA SOURCES ---
# Fetching the existing Lab VPC and Web Security Group.
data "aws_vpc" "lab_vpc" {
  filter {
    name   = "tag:Name"
    values = ["Lab VPC"]
  }
}

data "aws_security_group" "web_sg" {
  name = "Web Security Group"
}

# --- TASK 1: RDS SECURITY GROUP ---
# Creates a firewall rule that allows MySQL traffic (Port 3306) 
# only if it originates from the Web Security Group.
resource "aws_security_group" "db_sg" {
  name        = "DB Security Group"
  description = "Permit access from Web Security Group"
  vpc_id      = data.aws_vpc.lab_vpc.id

  ingress {
    description     = "MySQL access from Web Tier"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [data.aws_security_group.web_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# --- TASK 2: DB SUBNET GROUP ---
# Defines which private subnets in the VPC the RDS instance can use.
# Requires subnets in at least two different Availability Zones.
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  subnet_ids = ["subnet-xxxxxxxx", "subnet-yyyyyyyy"] # Replace with your Private Subnet IDs

  tags = {
    Name = "DB-Subnet-Group"
  }
}

# --- TASK 3: RDS MYSQL INSTANCE (MULTI-AZ) ---
# Provisions the managed database with synchronous replication.
resource "aws_db_instance" "lab_db" {
  identifier           = "lab-db"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  allocated_storage    = 20
  db_name              = "lab"
  username             = "main"
  password             = "lab-password"
  
  db_subnet_group_name = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  
  # High Availability Configuration
  multi_az             = true
  skip_final_snapshot  = true

  # Lab specific optimizations (not recommended for production)
  backup_retention_period = 0
  monitoring_interval     = 0 # Disables Enhanced Monitoring
}

# --- OUTPUTS ---
# Provides the endpoint needed for the web application configuration.
output "rds_endpoint" {
  value = aws_db_instance.lab_db.endpoint
}