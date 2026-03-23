# --- PROVIDER CONFIGURATION ---
# Sets the region to N. Virginia as required by the lab[cite: 5].
provider "aws" {
  region = "us-east-1"
}

# --- VPC SETUP ---
# Creates the main network boundary with the 10.0.0.0/16 CIDR block[cite: 6].
resource "aws_vpc" "lab_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true # Required for public DNS resolution[cite: 6].
  enable_dns_support   = true # Fixed: Maps to 'DNS resolution' in the console.

  tags = {
    Name = "lab-vpc"
  }
}

# --- INTERNET GATEWAY ---
# Allows communication between the VPC and the internet[cite: 9].
resource "aws_internet_gateway" "lab_igw" {
  vpc_id = aws_vpc.lab_vpc.id

  tags = {
    Name = "lab-igw"
  }
}

# --- PUBLIC SUBNETS ---
# Created in two different Availability Zones for high availability[cite: 10, 11].
resource "aws_subnet" "public_1" {
  vpc_id            = aws_vpc.lab_vpc.id
  cidr_block        = "10.0.0.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "lab-subnet-public1-us-east-1a" }
}

resource "aws_subnet" "public_2" {
  vpc_id            = aws_vpc.lab_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
  tags              = { Name = "lab-subnet-public2" }
}

# --- PRIVATE SUBNETS ---
# Subnets without direct internet access, used for internal resources[cite: 13, 14].
resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.lab_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "lab-subnet-private1-us-east-1a" }
}

resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.lab_vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "us-east-1b"
  tags              = { Name = "lab-subnet-private2" }
}

# --- NAT GATEWAY ---
# Provides internet connectivity to private subnets[cite: 9].
resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "lab_nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_1.id # Must be placed in a public subnet.

  tags = {
    Name = "lab-nat-public1-us-east-1a"
  }
}

# --- ROUTE TABLES ---
# Configures how traffic is directed out of the subnets[cite: 14].
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.lab_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab_igw.id
  }

  tags = { Name = "lab-rtb-public" }
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.lab_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.lab_nat.id
  }

  tags = { Name = "lab-rtb-private1-us-east-1a" }
}

# --- ROUTE TABLE ASSOCIATIONS ---
# Links the subnets to their respective routing rules[cite: 20, 26].
resource "aws_route_table_association" "pub_assoc_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "pub_assoc_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "priv_assoc_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "priv_assoc_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private_rt.id
}

# --- SECURITY GROUP ---
# Acts as a virtual firewall allowing HTTP traffic[cite: 28, 31].
resource "aws_security_group" "web_sg" {
  name        = "Web Security Group"
  description = "Enable HTTP access"
  vpc_id      = aws_vpc.lab_vpc.id

  ingress {
    description = "Permit web requests"
    from_port   = 80
    to_port     = 80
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

# --- EC2 WEB SERVER ---
# Launches the instance with the automated install script[cite: 34, 41].
resource "aws_instance" "web_server" {
  ami                         = "ami-0c101f26f147fa7fd" # Amazon Linux 2023
  instance_type               = "t2.micro"
  subnet_id                   = aws_subnet.public_2.id # Launched into public subnet[cite: 39].
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true # Enable Auto-assign public IP[cite: 39].
  key_name                    = "vockey" # Required lab key pair[cite: 38].

  # User Data script to install Apache and PHP[cite: 41].
  user_data = <<-EOF
              #!/bin/bash
              dnf install -y httpd wget php mariadb105-server
              wget https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-100-ACCLFO-2/2-lab2-vpc/s3/labapp.zip
              unzip lab-app.zip -d /var/www/html/
              chkconfig httpd on
              service httpd start
              EOF

  tags = {
    Name = "Web Server 1"
  }
}

# --- OUTPUTS ---
# Displays the Public DNS to access the web server[cite: 46].
output "web_server_url" {
  value = "http://${aws_instance.web_server.public_dns}"
}