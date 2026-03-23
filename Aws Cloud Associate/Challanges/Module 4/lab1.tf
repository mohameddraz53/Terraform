############################################
# Terraform Configuration
############################################

terraform {
  required_version = ">=1.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~>5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

############################################
# Variables
############################################

variable "source_bucket_name" {
  default = "<cafe-source-bucket-name>"
}

variable "destination_bucket_name" {
  default = "<cafe-destination-bucket-name>"
}

############################################
# S3 Bucket - Static Website (Source Bucket)
############################################

resource "aws_s3_bucket" "cafe_website" {

  bucket = var.source_bucket_name

  tags = {
    Name = "CafeStaticWebsite"
  }
}

############################################
# Enable Static Website Hosting
############################################

resource "aws_s3_bucket_website_configuration" "website_config" {

  bucket = aws_s3_bucket.cafe_website.id

  index_document {
    suffix = "index.html"
  }
}

############################################
# Disable Block Public Access
############################################

resource "aws_s3_bucket_public_access_block" "public_access" {

  bucket = aws_s3_bucket.cafe_website.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

############################################
# Bucket Policy (Public Read Access)
############################################

resource "aws_s3_bucket_policy" "public_read" {

  bucket = aws_s3_bucket.cafe_website.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = "*"

        Action = [
          "s3:GetObject"
        ]

        Resource = "${aws_s3_bucket.cafe_website.arn}/*"
      }
    ]
  })
}

############################################
# Enable Versioning (Data Protection)
############################################

resource "aws_s3_bucket_versioning" "versioning" {

  bucket = aws_s3_bucket.cafe_website.id

  versioning_configuration {
    status = "Enabled"
  }
}

############################################
# Lifecycle Rules
############################################

resource "aws_s3_bucket_lifecycle_configuration" "lifecycle" {

  bucket = aws_s3_bucket.cafe_website.id

  rule {

    id = "MoveOldVersions"

    status = "Enabled"

    noncurrent_version_transition {

      noncurrent_days = 30

      storage_class = "STANDARD_IA"
    }
  }

  rule {

    id = "DeleteOldVersions"

    status = "Enabled"

    noncurrent_version_expiration {

      noncurrent_days = 365
    }
  }
}

############################################
# Destination Bucket (DR)
############################################

resource "aws_s3_bucket" "dr_bucket" {

  bucket = var.destination_bucket_name

  tags = {
    Name = "CafeDisasterRecoveryBucket"
  }
}

resource "aws_s3_bucket_versioning" "dr_versioning" {

  bucket = aws_s3_bucket.dr_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

############################################
# IAM Role for Replication
############################################

resource "aws_iam_role" "replication_role" {

  name = "CafeRole"

  assume_role_policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {
        Effect = "Allow"

        Principal = {
          Service = "s3.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "replication_policy" {

  role = aws_iam_role.replication_role.id

  policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {
        Effect = "Allow"

        Action = [
          "s3:ListBucket",
          "s3:GetObject",
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags"
        ]

        Resource = "*"
      }
    ]
  })
}

############################################
# Cross Region Replication
############################################

resource "aws_s3_bucket_replication_configuration" "replication" {

  role   = aws_iam_role.replication_role.arn
  bucket = aws_s3_bucket.cafe_website.id

  rule {

    id = "CafeReplication"

    status = "Enabled"

    destination {

      bucket = aws_s3_bucket.dr_bucket.arn
    }
  }

  depends_on = [
    aws_s3_bucket_versioning.versioning,
    aws_s3_bucket_versioning.dr_versioning
  ]
}

############################################
# Steps That Cannot Be Done Automatically
############################################

# Step 1
# Download the website ZIP file from the lab

# Step 2
# Extract files locally:
# index.html
# css/
# images/

# Step 3
# Upload files manually or via CLI
#
# aws s3 cp index.html s3://<cafe-source-bucket-name>/
# aws s3 cp images/ s3://<cafe-source-bucket-name>/images/ --recursive
# aws s3 cp css/ s3://<cafe-source-bucket-name>/css/ --recursive

# Step 4
# Test website endpoint
#
# http://<cafe-source-bucket-name>.s3-website-us-east-1.amazonaws.com

# Step 5
# Edit index.html locally and upload again
# to create multiple versions