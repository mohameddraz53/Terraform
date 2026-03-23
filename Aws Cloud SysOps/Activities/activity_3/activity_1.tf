#############################################
# PROVIDER CONFIG (Fix Issue #1 - Region)
#############################################
provider "aws" {
  region = "us-east-1" # Lab requires this region
}

#############################################
# VARIABLES
#############################################
variable "key_name" {
  description = "Existing AWS Key Pair"
  type        = string
}

#############################################
# DATA SOURCES (Instead of CLI lookups)
#############################################

# Get default VPC (instead of searching manually in script)
data "aws_vpc" "default" {
  default = true
}

# Get subnet from default VPC (Fix subnet issue)
data "aws_subnet_ids" "default" {
  vpc_id = data.aws_vpc.default.id
}

# Get latest Amazon Linux 2 AMI (Fix AMI mismatch issue)
data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*"]
  }
}

#############################################
# SECURITY GROUP (Fix Issue #3 - Port 80)
#############################################
resource "aws_security_group" "web_sg" {
  name        = "mompopcafeSG"
  description = "Allow SSH and HTTP"
  vpc_id      = data.aws_vpc.default.id

  # SSH access
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP access (FIX for website not loading)
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # خروج (internet access)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

#############################################
# EC2 INSTANCE (Main Lab Resource)
#############################################
resource "aws_instance" "lamp_server" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  # Fix Issue #2 (SSH Key mismatch)
  key_name = var.key_name

  subnet_id = element(data.aws_subnet_ids.default.ids, 0)

  vpc_security_group_ids = [aws_security_group.web_sg.id]

  #############################################
  # USER DATA (Replaces user-data script)
  #############################################
  user_data = <<-EOF
              #!/bin/bash
              
              # Update system
              yum update -y

              # Install Apache, MariaDB, PHP (LAMP)
              yum install -y httpd mariadb-server php

              # Start Apache
              systemctl start httpd
              systemctl enable httpd

              # Simple test page (Fix Issue #3 validation)
              echo "Hello From Your Web Server!" > /var/www/html/index.html
              EOF

  tags = {
    Name = "mompopcafeserver"
  }
}

#############################################
# OUTPUTS
#############################################

# Public IP (used for SSH + browser)
output "public_ip" {
  value = aws_instance.lamp_server.public_ip
}

# Website URL
output "website_url" {
  value = "http://${aws_instance.lamp_server.public_ip}"
}