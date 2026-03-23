# AWS EC2 Lab (Terraform Version)

## Overview

This project recreates an AWS EC2 lab using Terraform instead of the AWS Management Console and CLI.

## It deploys:

Bastion Server (SSH access)
Web Server (HTTP access)
Security Groups
IAM Role for EC2 access
Architecture
VPC: Default VPC (Lab equivalent)
Subnet: Public Subnet
Bastion Server: SSH (port 22)
Web Server: HTTP (port 80) with auto-installed web app

## Prerequisites

Terraform installed
AWS CLI configured
Existing Key Pair (vockey)
