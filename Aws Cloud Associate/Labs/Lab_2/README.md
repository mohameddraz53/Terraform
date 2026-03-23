# Multi-Tier VPC Networking Foundation

## Project Overview

This project builds the core networking layer for a secure cloud environment. It implements public/private subnet segregation, internet connectivity via an IGW, and automated application server deployment.

## Architecture

- **VPC:** 10.0.0.0/16 with DNS Hostnames enabled.
- **Public Subnet:** 10.0.0.0/24 (Hosts the Web/App Server).
- **Private Subnet:** 10.0.2.0/24 (Isolated for Databases).
- **Connectivity:** Internet Gateway (IGW) and custom Route Tables.

## Technologies Used

- **Terraform**
- **Amazon VPC**
- **EC2 & User Data** (Bash Scripting for automated software install)

## Manual Verification (Task 6)

1. **Deployment:** Launch the EC2 "App Server" into the Public Subnet.
2. **Connectivity:** Access the server's Public IPv4 DNS in a browser.
3. **Result:** Loading the "Inventory App" page confirms the IGW, Route Tables, and Security Groups are correctly configured.
