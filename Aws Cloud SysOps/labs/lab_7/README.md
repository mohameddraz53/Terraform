# AWS Tagging Lab – Terraform

This project recreates **Lab 7 – Managing Resources with Tagging** using Terraform.

## Infrastructure

The deployment includes:

- VPC
- Public subnet
- Private subnet
- CommandHost EC2 instance (AWS CLI installed)
- Development EC2 instances
- Production EC2 instances

Each instance uses resource tags to enable automated management.

Example tags:

Project = ERPSystem  
Environment = development / production  
Version = 1.0

## Use Cases

Using AWS CLI you can:

Find instances by tag
