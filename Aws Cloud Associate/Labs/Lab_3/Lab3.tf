# --- FULL DEVOPS STACK ---
# Includes: IAM, S3, EBS, EFS, and RDS (Relational Database Service)

provider "aws" {
  region = "us-east-1"
}

# ==========================================
# 1. IDENTITY & ACCESS (IAM LAB)
# ==========================================

resource "aws_iam_user" "lab_users" {
  for_each = toset(["user-1", "user-2", "user-3"])
  name     = each.key
}

resource "aws_iam_group" "s3_support"  { name = "S3-Support" }
resource "aws_iam_group" "ec2_support" { name = "EC2-Support" }
resource "aws_iam_group" "ec2_admin"   { name = "EC2-Admin" }

resource "aws_iam_group_policy_attachment" "s3_ro" {
  group      = aws_iam_group.s3_support.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

resource "aws_iam_group_policy_attachment" "ec2_ro" {
  group      = aws_iam_group.ec2_support.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ReadOnlyAccess"
}

resource "aws_iam_group_policy" "ec2_admin_policy" {
  name  = "EC2-Admin-Policy"
  group = aws_iam_group.ec2_admin.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["ec2:Describe*", "ec2:StartInstances", "ec2:StopInstances"]
      Resource = "*"
    }]
  })
}

resource "aws_iam_user_group_membership" "assignments" {
  for_each = {
    "user-1" = [aws_iam_group.s3_support.name]
    "user-2" = [aws_iam_group.ec2_support.name]
    "user-3" = [aws_iam_group.ec2_admin.name]
  }
  user   = each.key
  groups = each.value
}

# ==========================================
# 2. DATABASE & NETWORKING (RDS LAB)
# ==========================================

# Security Group for the Database (Allows port 3306)
resource "aws_security_group" "db_sg" {
  name        = "DBSecurityGroup"
  description = "Allow port 3306 for MySQL"

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"] # Restricted to VPC range
  }
}

# RDS MySQL Instance
resource "aws_db_instance" "lab_db" {
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  db_name              = "labdb"
  username             = "admin"
  password             = "Lab-Password123" # Secure in production with Secrets Manager
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true
  vpc_security_group_ids = [aws_security_group.db_sg.id]
}

# ==========================================
# 3. STORAGE (S3, EBS, EFS)
# ==========================================

# S3 Bucket with Versioning
resource "aws_s3_bucket" "lab_bucket" {
  bucket = "draz-final-stack-2026"
}

resource "aws_s3_bucket_versioning" "v" {
  bucket = aws_s3_bucket.lab_bucket.id
  versioning_configuration { status = "Enabled" }
}

# Elastic File System (EFS)
resource "aws_efs_file_system" "shared_storage" {
  creation_token = "shared-efs"
  tags           = { Name = "SharedLabStorage" }
}

# ==============================================================================
# MANUAL VERIFICATION STEPS (TASK 3 & RDS CONNECTIVITY)
# ==============================================================================
/*
  --- IAM VERIFICATION (TASK 3) ---
  1. Login as 'user-1': Access S3 (Success) | Access EC2 (Fail).
  2. Login as 'user-2': View EC2 (Success) | Stop EC2 (Fail).
  3. Login as 'user-3': View EC2 (Success) | Stop EC2 (Success).

  --- RDS VERIFICATION ---
  1. Open the RDS Console and find the 'Endpoint' of your MySQL instance.
  2. From an EC2 instance in the same VPC, test connectivity:
     mysql -h <YOUR-ENDPOINT> -P 3306 -u admin -p
  3. Enter the password and create a table to verify write permissions.

  --- S3 CHALLENGE ---
  1. Sync local folder: aws s3 sync ./files s3://draz-final-stack-2026/files/ --delete
  2. Test Recovery: Delete a local file, re-sync, then use 'aws s3api get-object' 
     with the specific VersionId to restore it.
*/

output "db_endpoint" {
  value = aws_db_instance.lab_db.endpoint
}

output "iam_signin_url" {
  value = "https://${data.aws_caller_identity.current.account_id}.signin.aws.amazon.com/console"
}

data "aws_caller_identity" "current" {}