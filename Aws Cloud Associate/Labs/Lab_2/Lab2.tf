# --- CONSOLIDATED AWS LAB INFRASTRUCTURE ---
# Includes Storage (S3/EBS), IAM Security, and Elastic File System (EFS)

provider "aws" {
  region = "us-east-1"
}

# ==========================================
# 1. IDENTITY & ACCESS (IAM GUIDED LAB)
# ==========================================

# Create users: user-1, user-2, user-3 [cite: 780-783]
resource "aws_iam_user" "lab_users" {
  for_each = toset(["user-1", "user-2", "user-3"])
  name     = each.key
}

# Define Groups [cite: 792-795]
resource "aws_iam_group" "s3_support"  { name = "S3-Support" }
resource "aws_iam_group" "ec2_support" { name = "EC2-Support" }
resource "aws_iam_group" "ec2_admin"   { name = "EC2-Admin" }

# Attach AmazonS3ReadOnlyAccess to S3-Support [cite: 813-816]
resource "aws_iam_group_policy_attachment" "s3_ro" {
  group      = aws_iam_group.s3_support.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# Attach AmazonEC2ReadOnlyAccess to EC2-Support [cite: 798-805]
resource "aws_iam_group_policy_attachment" "ec2_ro" {
  group      = aws_iam_group.ec2_support.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ReadOnlyAccess"
}

# Create Inline Policy for EC2-Admin [cite: 820-824]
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

# Assign Users to Groups [cite: 830]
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
# 2. STORAGE & CHALLENGE (LAB 5)
# ==========================================

# S3 Bucket with Versioning (The Challenge) [cite: 530-539, 715]
resource "aws_s3_bucket" "lab_bucket" {
  bucket = "draz-lab-storage-2026"
}

resource "aws_s3_bucket_versioning" "v" {
  bucket = aws_s3_bucket.lab_bucket.id
  versioning_configuration { status = "Enabled" }
}

# EC2 Processor Instance with S3 Access [cite: 540-547, 526]
resource "aws_iam_role" "processor_role" {
  name = "S3BucketAccess"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Action = "sts:AssumeRole", Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" } }]
  })
}

resource "aws_iam_role_policy_attachment" "p_s3" {
  role       = aws_iam_role.processor_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

resource "aws_iam_instance_profile" "p_profile" {
  name = "ProcessorProfile"
  role = aws_iam_role.processor_role.name
}

resource "aws_instance" "processor" {
  ami                  = "ami-0c55b159cbfafe1f0"
  instance_type        = "t2.micro"
  iam_instance_profile = aws_iam_instance_profile.p_profile.name
  tags                 = { Name = "Processor" }
}

# ==========================================
# 3. SHARED STORAGE (EFS LAB)
# ==========================================

# Create Elastic File System [cite: 944]
resource "aws_efs_file_system" "lab_efs" {
  creation_token = "lab-efs"
  tags           = { Name = "LabEFS" }
}

# ==============================================================================
# TASK 3: SIGN IN AND TEST USER PERMISSIONS (MANUAL VERIFICATION) [cite: 855-920]
# ==============================================================================
/*
  3.1: GET THE CONSOLE SIGN-IN URL [cite: 857-862]
  - Copy the output 'iam_signin_url' and open it in a PRIVATE/INCOGNITO browser window.

  3.2: TEST USER-1 (S3 STORAGE SUPPORT) [cite: 863-881]
  - Credentials: IAM user name: user-1 | Password: Lab-Password1
  - Test S3: Navigate to S3 and browse bucket contents (SUCCESS).
  - Test EC2: Navigate to EC2 > Instances. Error: "Not authorized to perform this operation" (SUCCESSFUL RESTRICTION).

  3.3: TEST USER-2 (EC2 SUPPORT) [cite: 882-904]
  - Credentials: IAM user name: user-2 | Password: Lab-Password2
  - Test EC2: You can see the instances (SUCCESS).
  - Test EC2 Action: Select instance > Stop. Error: "Not authorized to perform this operation" (SUCCESSFUL READ-ONLY).
  - Test S3: Navigate to S3. Error: "You don't have permissions to list buckets" (SUCCESSFUL RESTRICTION).

  3.4: TEST USER-3 (EC2 ADMINISTRATOR) [cite: 905-920]
  - Credentials: IAM user name: user-3 | Password: Lab-Password3
  - Test EC2: Navigate to EC2 > Instances.
  - Test EC2 Action: Select instance > Stop. Result: Instance state changes to "Stopping" (SUCCESSFUL ADMIN PRIVILEGE).
*/

output "iam_signin_url" {
  value = "https://${data.aws_caller_identity.current.account_id}.signin.aws.amazon.com/console"
}

data "aws_caller_identity" "current" {}