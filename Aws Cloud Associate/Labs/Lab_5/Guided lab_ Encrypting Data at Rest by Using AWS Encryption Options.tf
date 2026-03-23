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
# Task 1 - S3 Bucket with Default Encryption
############################################

resource "aws_s3_bucket" "image_bucket" {
  bucket = "imagebucket-terraform-demo-12345"
}

resource "aws_s3_bucket_server_side_encryption_configuration" "default_encryption" {
  bucket = aws_s3_bucket.image_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256" # SSE-S3
    }
  }
}

##########################################################
# Step from lab (cannot be automated easily in Terraform)
##########################################################

# Upload file clock.png to the bucket
# Grant public-read permission
# Verify encryption from AWS console
# Open Object URL to confirm access


############################################
# Task 2 - Create AWS KMS Key
############################################

resource "aws_kms_key" "lab_kms_key" {
  description             = "KMS key for EBS encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}

resource "aws_kms_alias" "kms_alias" {
  name          = "alias/MyKMSKey"
  target_key_id = aws_kms_key.lab_kms_key.key_id
}

############################################
# EC2 Instance (LabInstance)
############################################

resource "aws_instance" "lab_instance" {

  ami           = "ami-063d43db0594b521b"
  instance_type = "t2.micro"

  tags = {
    Name = "LabInstance"
  }
}

############################################
# Task 3 - Create Encrypted EBS Volume
############################################

resource "aws_ebs_volume" "encrypted_volume" {

  availability_zone = aws_instance.lab_instance.availability_zone
  size              = 1

  encrypted = true
  kms_key_id = aws_kms_key.lab_kms_key.arn

  tags = {
    Name = "EncryptedLabVolume"
  }
}

############################################
# Attach Volume to EC2
############################################

resource "aws_volume_attachment" "volume_attach" {

  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.encrypted_volume.id
  instance_id = aws_instance.lab_instance.id
}

#############################################################
# Task 4 - Disable / Enable KMS Key (Terraform cannot simulate
# lab testing behaviour dynamically)
#############################################################

# Steps done manually in AWS Console:
#
# 1. Disable the KMS Key
# 2. Detach the EBS Volume
# 3. Try attaching again → it should FAIL
# 4. Re-enable the KMS key
# 5. Attach the volume again → it should succeed


#############################################################
# Task 5 - CloudTrail Analysis
#############################################################

# CloudTrail automatically logs KMS API calls.
# The following events can be viewed manually:
#
# - CreateGrant
# - Decrypt
# - GenerateDataKeyWithoutPlaintext
#
# These events appear in:
# AWS Console → CloudTrail → Event History


#############################################################
# Task 6 - Key Rotation
#############################################################

# Already enabled in Terraform:
# enable_key_rotation = true
