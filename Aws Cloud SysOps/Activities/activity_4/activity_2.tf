#############################################
# 1. PROVIDER & VARIABLES
#############################################
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

variable "domain_name" {
  type = string
}

variable "key_name" {
  type = string
}

#############################################
# 2. NETWORK & AMI
#############################################
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

#############################################
# 3. SECURITY GROUP
#############################################
resource "aws_security_group" "web_sg" {
  name   = "mompop-failover-sg-unique"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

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

#############################################
# 4. EC2 INSTANCES
#############################################
resource "aws_instance" "primary" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = data.aws_subnets.default.ids[0]
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "Primary Server" > /var/www/html/index.html
              mkdir -p /var/www/html/mompopcafe
              echo "Primary MomPopCafe" > /var/www/html/mompopcafe/index.html
              EOF

  tags = { Name = "Primary-Instance" }
}

resource "aws_instance" "secondary" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = data.aws_subnets.default.ids[1]
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "Secondary Server" > /var/www/html/index.html
              mkdir -p /var/www/html/mompopcafe
              echo "Secondary MomPopCafe" > /var/www/html/mompopcafe/index.html
              EOF

  tags = { Name = "Secondary-Instance" }
}

#############################################
# 5. ROUTE 53 & FAILOVER RECORDS
#############################################
resource "aws_route53_zone" "main" {
  name = var.domain_name
}

resource "aws_route53_health_check" "primary_check" {
  ip_address        = aws_instance.primary.public_ip
  port              = 80
  type              = "HTTP"
  resource_path     = "/mompopcafe"
  request_interval  = 30
  failure_threshold = 3
}

resource "aws_route53_record" "primary" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "www.${var.domain_name}"
  type    = "A"
  ttl     = 60

  records         = [aws_instance.primary.public_ip]
  
  # Failover Routing Logic
  set_identifier  = "primary-failover-id"
  failover_routing_policy {
    type = "PRIMARY"
  }
  health_check_id = aws_route53_health_check.primary_check.id
}

resource "aws_route53_record" "secondary" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "www.${var.domain_name}"
  type    = "A"
  ttl     = 60

  records        = [aws_instance.secondary.public_ip]
  
  # Failover Routing Logic
  set_identifier = "secondary-failover-id"
  failover_routing_policy {
    type = "SECONDARY"
  }
}

#############################################
# 6. OUTPUTS
#############################################
output "website_url" {
  value = "http://www.${var.domain_name}/mompopcafe"
}