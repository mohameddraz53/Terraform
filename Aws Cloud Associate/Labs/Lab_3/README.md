# Managed Relational Database Infrastructure

## Project Overview

Implementation of a managed MySQL database environment using Amazon RDS. This lab focuses on database isolation within private subnets and configuring application-to-database connectivity.

## Architecture

- **Engine:** MySQL 8.0 (Free Tier t3.micro).
- **Security:** Security Group rules restricted to allow ingress on port 3306 only from the Application Server.
- **Storage:** 20GB General Purpose SSD.

## Technologies Used

- **Amazon RDS**
- **VPC Security Groups**
- **AWS Secrets Manager** (Integration for credential security)

## Manual Verification (Task 3)

1. **Connectivity:** Input the RDS Endpoint into the App Server's "Settings" page.
2. **Persistence:** Add an item to the Inventory. If successful, the App Server is correctly communicating with the RDS instance in the private subnet.
