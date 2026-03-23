#!/bin/bash

# Create a workspace
mkdir -p cafe-devops && cd cafe-devops

# Task 2.1: Download the required Lab Artifacts
echo "Downloading Lab Artifacts..."
curl -O https://aws-tc-largeobjects.s3-us-west-2.amazonaws.com/CUR-TF-200-RESOPS/activity5vocareum/pymysql-0.9.3.zip
curl -O https://aws-tc-largeobjects.s3-us-west-2.amazonaws.com/CUR-TF-200-RESOPS/activity5vocareum/salesAnalysisReportDataExtractor.zip

# Initialize and Apply Terraform
terraform init
terraform apply -auto-approve