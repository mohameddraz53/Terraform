# ☁️ Project 2: AWS VPC for the Café (Terraform)

## This project automates the creation of a standard 2-tier AWS networking environment based on the AWS Academy Module 6 Challenge Lab.

# Infrastructure Components:

- VPC: 10.0.0.0/16

# Subnets:

- Public Subnet (us-east-1a) for Bastion/Web servers.
- Private Subnet (us-east-1a) for Databases/Internal apps.
- Gateways: Internet Gateway (IGW) for public access.
- Routing: Public Route Table with IGW association.
- Security: CafeSG allowing HTTP (80) and SSH (22).

# Deployment Steps:

# Initialize Terraform:

- terraform init
- Review Changes:
- terraform plan
- Apply Infrastructure
