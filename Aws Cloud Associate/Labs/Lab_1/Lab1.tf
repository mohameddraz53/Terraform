# --- TASK 1: USER & GROUP PROVISIONING ---

# 1. Create the three required IAM users
resource "aws_iam_user" "lab_users" {
  for_each = toset(["user-1", "user-2", "user-3"])
  name     = each.key
}

# 2. Define the three functional User Groups
resource "aws_iam_group" "s3_support"  { name = "S3-Support" }
resource "aws_iam_group" "ec2_support" { name = "EC2-Support" }
resource "aws_iam_group" "ec2_admin"   { name = "EC2-Admin" }

# --- TASK 1: POLICY ASSIGNMENT ---

# 3. Attach AWS Managed Policies to Support Groups
resource "aws_iam_group_policy_attachment" "s3_readonly" {
  group      = aws_iam_group.s3_support.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

resource "aws_iam_group_policy_attachment" "ec2_readonly" {
  group      = aws_iam_group.ec2_support.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ReadOnlyAccess"
}

# 4. Create Custom Inline Policy for EC2-Admin Group
resource "aws_iam_group_policy" "ec2_admin_inline" {
  name  = "EC2-Admin-Policy"
  group = aws_iam_group.ec2_admin.name

  # Policy grants View (Describe) and Management (Start/Stop) capabilities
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

# --- TASK 2: GROUP MEMBERSHIP (Business Scenario) ---

resource "aws_iam_user_group_membership" "assignments" {
  for_each = {
    "user-1" = [aws_iam_group.s3_support.name]
    "user-2" = [aws_iam_group.ec2_support.name]
    "user-3" = [aws_iam_group.ec2_admin.name]
  }
  user   = each.key
  groups = each.value
}

# --- OUTPUTS ---
output "signin_url" {
  description = "IAM User Sign-in URL"
  value       = "https://${data.aws_caller_identity.current.account_id}.signin.aws.amazon.com/console"
}

data "aws_caller_identity" "current" {}
# ==============================================================================
# TASK 3: SIGN IN AND TEST USER PERMISSIONS (MANUAL VERIFICATION STEPS)
# ==============================================================================
/*
  STEP 3.1: GET THE CONSOLE SIGN-IN URL
  1. Go to the IAM Dashboard in the AWS Console.
  2. Locate the 'Sign-in URL for IAM users' (e.g., https://<ACCOUNT_ID>.signin.aws.amazon.com/console).
  3. Copy this link and open it in a PRIVATE/INCOGNITO browser window.

  STEP 3.2: TEST USER-1 (S3 STORAGE SUPPORT)
  1. Login as 'user-1' with password 'Lab-Password1'.
  2. Navigate to S3: You should be able to see buckets and browse contents (Success).
  3. Navigate to EC2 > Instances: You should see an "API Error" or "Not Authorized" (Expected Failure).

  STEP 3.3: TEST USER-2 (EC2 SUPPORT)
  1. Logout user-1 and Login as 'user-2' with password 'Lab-Password2'.
  2. Navigate to EC2 > Instances: You can see the instances (Success).
  3. Attempt to 'Stop Instance': You should receive an "Unauthorized" error (Expected Failure - ReadOnly).
  4. Navigate to S3: You should see a permissions error (Expected Failure).

  STEP 3.4: TEST USER-3 (EC2 ADMINISTRATOR)
  1. Logout user-2 and Login as 'user-3' with password 'Lab-Password3'.
  2. Navigate to EC2 > Instances: Select the instance.
  3. Attempt to 'Stop Instance': The action should be SUCCESSFUL (Instance state: Stopping).
*/

output "iam_signin_url" {
  description = "Use this URL to perform the Task 3 manual tests"
  value       = "https://${data.aws_caller_identity.current.account_id}.signin.aws.amazon.com/console"
}

data "aws_caller_identity" "current" {}