# 1. Define IAM Users
resource "aws_iam_user" "users" {
  for_each = toset(["user-1", "user-2", "user-3"])
  name     = each.key
}

# 2. Define IAM Groups
resource "aws_iam_group" "s3_support" {
  name = "S3-Support"
}

resource "aws_iam_group" "ec2_support" {
  name = "EC2-Support"
}

resource "aws_iam_group" "ec2_admin" {
  name = "EC2-Admin"
}

# 3. Attach Managed Policies to Groups (Task 1 & 2)
# S3-Support gets Read-Only access to S3 [cite: 104, 108]
resource "aws_iam_group_policy_attachment" "s3_readonly" {
  group      = aws_iam_group.s3_support.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# EC2-Support gets Read-Only access to EC2 [cite: 92, 104]
resource "aws_iam_group_policy_attachment" "ec2_readonly" {
  group      = aws_iam_group.ec2_support.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ReadOnlyAccess"
}

# 4. Create and Attach Inline Policy for EC2-Admin (Task 1)
# Allows viewing, starting, and stopping EC2 instances 
resource "aws_iam_group_policy" "ec2_admin_inline" {
  name  = "EC2-Admin-Inline-Policy"
  group = aws_iam_group.ec2_admin.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "ec2:Describe*",
          "ec2:StartInstances",
          "ec2:StopInstances"
        ]
        Resource = "*"
      }
    ]
  })
}

# 5. Add Users to Groups (Task 2)
# user-1 -> S3-Support [cite: 104, 111]
resource "aws_iam_group_membership" "s3_support_members" {
  name = "s3-support-membership"
  users = [aws_iam_user.users["user-1"].name]
  group = aws_iam_group.s3_support.name
}

# user-2 -> EC2-Support [cite: 104, 121]
resource "aws_iam_group_membership" "ec2_support_members" {
  name = "ec2-support-membership"
  users = [aws_iam_user.users["user-2"].name]
  group = aws_iam_group.ec2_support.name
}

# user-3 -> EC2-Admin [cite: 104, 125]
resource "aws_iam_group_membership" "ec2_admin_members" {
  name = "ec2-admin-membership"
  users = [aws_iam_user.users["user-3"].name]
  group = aws_iam_group.ec2_admin.name
}