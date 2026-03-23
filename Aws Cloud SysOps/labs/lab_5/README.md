## AWS Lab 5 – Managing Storage (Terraform)

This project implements **AWS Storage Management Lab** using **Terraform**.
It provisions the required AWS infrastructure and demonstrates how to manage **EBS snapshots and Amazon S3 storage**.

# Architecture

The infrastructure includes:

- VPC with a public subnet
- Security Group
- Two EC2 instances:
  - **CommandHost** – used for administration and AWS CLI operations
  - **Processor** – target instance for snapshot operations

- IAM Role with S3 access
- S3 Bucket with **Versioning Enabled**
- Example **EBS Snapshot**

# Technologies Used

- Terraform
- AWS EC2
- AWS S3
- AWS IAM
- AWS EBS
- AWS CLI
