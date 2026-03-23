provider "aws" {
  region = "us-east-1" # keep same region as lab
}

# -------------------------------
# Data مصادر (بدل CLI commands)
# -------------------------------

# Get latest Amazon Linux 2023 AMI
data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2"
}

# Get default VPC (Lab VPC equivalent)
data "aws_vpc" "lab_vpc" {
  default = true
}

# Get public subnet
data "aws_subnets" "public_subnet" {
  filter {
    name   = "tag:Name"
    values = ["Public Subnet"]
  }
}

# -------------------------------
# Security Groups
# -------------------------------

# Bastion Security Group (SSH only)
resource "aws_security_group" "bastion_sg" {
  name        = "Bastion security group"
  description = "Permit SSH connections"
  vpc_id      = data.aws_vpc.lab_vpc.id

  ingress {
    description = "SSH"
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

# Web Security Group (HTTP)
resource "aws_security_group" "web_sg" {
  name   = "WebSecurityGroup"
  vpc_id = data.aws_vpc.lab_vpc.id

  ingress {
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

# -------------------------------
# IAM Role for Bastion
# -------------------------------

resource "aws_iam_role" "bastion_role" {
  name = "Bastion-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_instance_profile" "bastion_profile" {
  name = "Bastion-Profile"
  role = aws_iam_role.bastion_role.name
}

# -------------------------------
# Bastion EC2 Instance
# -------------------------------

resource "aws_instance" "bastion" {
  ami                         = data.aws_ssm_parameter.amazon_linux.value
  instance_type               = "t2.micro"
  subnet_id                   = data.aws_subnets.public_subnet.ids[0]
  vpc_security_group_ids      = [aws_security_group.bastion_sg.id]
  associate_public_ip_address = true
  key_name                    = "vockey"

  iam_instance_profile = aws_iam_instance_profile.bastion_profile.name

  tags = {
    Name = "Bastion Server"
  }
}

# -------------------------------
# Web Server User Data
# -------------------------------

data "http" "userdata" {
  url = "https://aws-tc-largeobjects.s3.amazonaws.com/ILT-TF-200-ACSOPS-1/lab-2-ec2-linux/UserData.txt"
}

# -------------------------------
# Web Server EC2 Instance
# -------------------------------

resource "aws_instance" "web" {
  ami                         = data.aws_ssm_parameter.amazon_linux.value
  instance_type               = "t2.micro"
  subnet_id                   = data.aws_subnets.public_subnet.ids[0]
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true

  user_data = data.http.userdata.response_body

  tags = {
    Name = "Web Server"
  }
}

# -------------------------------
# Outputs
# -------------------------------

output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "web_public_dns" {
  value = aws_instance.web.public_dns
}