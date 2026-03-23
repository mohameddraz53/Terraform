############################################
# Terraform Configuration
############################################

terraform {
  required_version = ">= 1.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

############################################
# Cognito User Pool
############################################

resource "aws_cognito_user_pool" "bird_app_pool" {

  name = "bird_app"

  username_attributes = []

  alias_attributes = [
    "preferred_username"
  ]

  password_policy {
    minimum_length = 8
  }

  auto_verified_attributes = []

}

############################################
# Cognito App Client
############################################

resource "aws_cognito_user_pool_client" "bird_app_client" {

  name         = "bird_app_client"
  user_pool_id = aws_cognito_user_pool.bird_app_pool.id

  generate_secret = false

  explicit_auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH"
  ]

  callback_urls = [
    "https://example.cloudfront.net/callback.html"
  ]

  allowed_oauth_flows = [
    "code",
    "implicit"
  ]

  allowed_oauth_scopes = [
    "email",
    "openid"
  ]

  allowed_oauth_flows_user_pool_client = true
}

############################################
# Cognito Domain
############################################

resource "aws_cognito_user_pool_domain" "bird_domain" {

  domain       = "birdapp-auth-example"
  user_pool_id = aws_cognito_user_pool.bird_app_pool.id
}

############################################
# Cognito User Group (Administrators)
############################################

resource "aws_cognito_user_group" "admins" {

  name         = "Administrators"
  user_pool_id = aws_cognito_user_pool.bird_app_pool.id
  description  = "Admin group for bird application"
}

############################################
# Cognito Identity Pool
############################################

resource "aws_cognito_identity_pool" "bird_identity_pool" {

  identity_pool_name = "bird_app_identity_pool"

  allow_unauthenticated_identities = false

  cognito_identity_providers {

    client_id               = aws_cognito_user_pool_client.bird_app_client.id
    provider_name           = aws_cognito_user_pool.bird_app_pool.endpoint
    server_side_token_check = true
  }
}

############################################
# IAM Role for Authenticated Users
############################################

resource "aws_iam_role" "cognito_authenticated_role" {

  name = "Cognito_BirdApp_Authenticated"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Federated = "cognito-identity.amazonaws.com"
        },
        Action = "sts:AssumeRoleWithWebIdentity",
        Condition = {
          StringEquals = {
            "cognito-identity.amazonaws.com:aud" = aws_cognito_identity_pool.bird_identity_pool.id
          },
          "ForAnyValue:StringLike" = {
            "cognito-identity.amazonaws.com:amr" = "authenticated"
          }
        }
      }
    ]
  })
}

############################################
# Attach Role to Identity Pool
############################################

resource "aws_cognito_identity_pool_roles_attachment" "main" {

  identity_pool_id = aws_cognito_identity_pool.bird_identity_pool.id

  roles = {
    authenticated = aws_iam_role.cognito_authenticated_role.arn
  }
}

#########################################################
# Steps from Lab That Cannot Be Implemented via Terraform
#########################################################

# 1 Download Birds Application Code
#
# wget https://aws-tc-largeobjects.../code.zip
# unzip code.zip
# cd resources
# ./setup.sh


# 2 Setup Cloud9 Environment
#
# Open Cloud9
# Run setup scripts
# Start NodeJS server


# 3 Upload website to S3
#
# aws s3 cp website s3://<bucket> --recursive


# 4 Modify config.js
#
# Add:
#
# CONFIG.COGNITO_DOMAIN_STR
# CONFIG.COGNITO_USER_POOL_ID_STR
# CONFIG.COGNITO_USER_POOL_CLIENT_ID_STR
# CONFIG.CLOUDFRONT_DISTRO_STR
# CONFIG.COGNITO_IDENTITY_POOL_ID_STR


# 5 Modify auth.js
#
# Configure AWS.CognitoIdentityCredentials


# 6 Restart Node Server
#
# npm start


# 7 Create Users (Manual Step)
#
# testuser
# admin


# 8 Add admin to Administrators group


# 9 Test Authentication
#
# Login through Cognito Hosted UI


# 10 Test Authorization
#
# Access DynamoDB using temporary credentials from Identity Pool