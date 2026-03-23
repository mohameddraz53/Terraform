# --- HEAD COMMENT: AWS SYSTEMS MANAGER (SSM) AUTOMATION ---
# This script sets up SSM Inventory, executes a Run Command to install 
# a web dashboard, and manages application settings via Parameter Store.

provider "aws" {
  region = "us-east-1"
}

# --- TASK 1: DATA SOURCES ---
# Locating the pre-provisioned Managed Instance.
data "aws_instance" "managed_instance" {
  filter {
    name   = "tag:Name"
    values = ["Managed Instance"]
  }
}

# --- TASK 1: SSM INVENTORY ---
# Sets up a policy to collect metadata (apps, AWS components, etc.) from the instance.
resource "aws_ssm_association" "inventory" {
  name = "AWS-GatherSoftwareInventory"

  targets {
    key    = "InstanceIds"
    values = [data.aws_instance.managed_instance.id]
  }

  schedule_expression = "rate(30 minutes)"
}

# --- TASK 2: RUN COMMAND (INSTALL DASHBOARD) ---
# In Terraform, we can trigger a remote command using the 'aws_ssm_association'
# or by invoking a document. Here we reference the custom document.
resource "aws_ssm_association" "install_dashboard" {
  name = "InstallDashboardApp" # Name of the document from Task 14

  targets {
    key    = "InstanceIds"
    values = [data.aws_instance.managed_instance.id]
  }
}

# --- TASK 3: PARAMETER STORE ---
# Creates a hierarchical configuration for the application.
resource "aws_ssm_parameter" "beta_features" {
  name        = "/dashboard/show-beta-features"
  description = "Display beta features"
  type        = "String"
  value       = "True"

  tags = {
    Environment = "Lab"
  }
}

# --- OUTPUTS ---
output "managed_instance_ip" {
  value = data.aws_instance.managed_instance.public_ip
}

output "parameter_arn" {
  value = aws_ssm_parameter.beta_features.arn
}