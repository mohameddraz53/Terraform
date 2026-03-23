provider "aws" {
  region = "us-east-1"
}
# ==========================================
# 1. NETWORKING LAYER (VPC Lab)
# ==========================================

resource "aws_vpc" "lab_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "Lab VPC" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.lab_vpc.id
  tags   = { Name = "Lab IGW" }
}

resource "aws_subnet" "public_subnet" {
  vpc_id            = aws_vpc.lab_vpc.id
  cidr_block        = "10.0.0.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "Public Subnet" }
}

resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.lab_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "Private Subnet" }
}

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

# ==========================================
# 2. IDENTITY & ACCESS (IAM Lab)
# ==========================================

resource "aws_iam_user" "lab_users" {
  for_each = toset(["user-1", "user-2", "user-3"])
  name     = each.key
}

resource "aws_iam_group" "groups" {
  for_each = toset(["S3-Support", "EC2-Support", "EC2-Admin"])
  name     = each.key
}

resource "aws_iam_group_policy_attachment" "managed_policies" {
  for_each = {
    "S3-Support"  = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
    "EC2-Support" = "arn:aws:iam::aws:policy/AmazonEC2ReadOnlyAccess"
  }
  group      = aws_iam_group.groups[each.key].name
  policy_arn = each.value
}

resource "aws_iam_group_policy" "ec2_admin_inline" {
  name  = "EC2-Admin-Policy"
  group = aws_iam_group.groups["EC2-Admin"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["ec2:Describe*", "ec2:StartInstances", "ec2:StopInstances"]
      Resource = "*"
    }]
  })
}

# ==========================================
# 3. COMPUTE & DATABASE (EC2 & RDS Labs)
# ==========================================

resource "aws_security_group" "app_sg" {
  name   = "AppSecurityGroup"
  vpc_id = aws_vpc.lab_vpc.id
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app_server" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  tags          = { Name = "Application Server" }
}

resource "aws_db_instance" "lab_db" {
  allocated_storage      = 20
  engine                 = "mysql"
  instance_class         = "db.t3.micro"
  db_name                = "labdb"
  username               = "admin"
  password               = "Lab-Password123"
  db_subnet_group_name   = aws_db_subnet_group.db_subnets.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  skip_final_snapshot    = true
}

resource "aws_db_subnet_group" "db_subnets" {
  name       = "main"
  subnet_ids = [aws_subnet.private_subnet.id, aws_subnet.public_subnet.id] # RDS requires 2 AZs usually
}

resource "aws_security_group" "db_sg" {
  name   = "DBSecurityGroup"
  vpc_id = aws_vpc.lab_vpc.id
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }
}
# ==========================================
# TASK 3: CREATING AN INTERNET GATEWAY
# ==========================================

resource "aws_internet_gateway" "lab_igw" {
  vpc_id = aws_vpc.lab_vpc.id # This performs the "Attach to VPC" action
  tags   = { Name = "Lab IGW" }
}

# ==========================================
# TASK 4: CONFIGURING ROUTE TABLES
# ==========================================

# 1. Rename existing default route table (Manual Step 31-35)
# In Terraform, we manage the 'main' route table as the Private one
resource "aws_default_route_table" "private_rt" {
  default_route_table_id = aws_vpc.lab_vpc.default_route_table_id
  tags                   = { Name = "Private Route Table" }
}

# 2. Create Public Route Table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.lab_vpc.id
  tags   = { Name = "Public Route Table" }
}

# 3. Add Route to Internet Gateway (0.0.0.0/0)
resource "aws_route" "internet_access" {
  route_table_id         = aws_route_table.public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.lab_igw.id
}

# 4. Associate Public Subnet with Public Route Table
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# =================================================
# TASK 5: SECURITY GROUP FOR THE APPLICATION SERVER
# =================================================

resource "aws_security_group" "app_sg" {
  name        = "App-SG"
  description = "Allow HTTP traffic"
  vpc_id      = aws_vpc.lab_vpc.id

  # Inbound Rule: Allow port 80 from anywhere
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow web access"
  }

  # Outbound Rule: Allow all (Standard default)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# =================================================
# TASK 6: LAUNCHING AN APPLICATION SERVER
# =================================================

resource "aws_instance" "app_server" {
  ami                         = "ami-0c55b159cbfafe1f0" # Amazon Linux 2023 (example)
  instance_type               = "t2.micro"
  key_name                    = "vockey"
  subnet_id                   = aws_subnet.public_subnet.id
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  associate_public_ip_address = true
  iam_instance_profile        = "Inventory-App-Role" # Pre-created in lab

  # User Data Script for Software Installation
  user_data = <<-EOF
    #!/bin/bash
    dnf install -y httpd wget php-fpm php-mysqli php-json php php-devel
    dnf install -y mariadb105-server
    wget https://aws-tc-largeobjects.s3-us-west-2.amazonaws.com/CUR-TF-200-ACACAD-3-113230/06-lab-mod7-guidedVPC/s3/scripts/al2023-inventory-app.zip -O inventory-app.zip
    unzip inventory-app.zip -d /var/www/html/
    wget https://docs.aws.amazon.com/aws-sdk-php/v3/download/aws.zip
    unzip aws.zip -d /var/www/html
    systemctl enable httpd
    systemctl start httpd
  EOF

  tags = { Name = "App Server" }
}

# ==============================================================================
# MANUAL VERIFICATION STEPS (TASK 6 CONT.)
# ==============================================================================
/*
  54. Wait for Instance Status:
      Check the EC2 Console until 'App Server' shows "2/2 checks passed".

  55-57. Test the Application:
      - Copy the 'Public IPv4 DNS' or 'Public IP' from the instance details.
      - Paste the value into a new browser tab.
      - Result: You should see the "Inventory Application" page.
      - Message: "Please configure Settings to connect to database" confirms 
        the public subnet and networking are correctly configured.
*/

output "app_server_public_dns" {
  value = aws_instance.app_server.public_dns
}