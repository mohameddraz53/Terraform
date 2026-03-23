# 🧪 Guided Lab: Creating a VPC Peering Connection (Terraform)

## 📌 Overview

This lab demonstrates how to build a **two-tier architecture** in AWS using **Terraform**, where an application server communicates securely with a database server across two separate VPCs using **VPC Peering**.

---

## 🎯 Objectives

By completing this lab, you will:

- Create two separate VPCs (Application & Database)
- Launch EC2 instances in each VPC
- Configure security groups for controlled access
- Establish a VPC Peering connection
- Update route tables for inter-VPC communication
- Verify connectivity between instances

---

## 🏗️ Architecture

- **VPC A (Application Layer)**
  - CIDR: `10.0.0.0/24`
  - Contains public subnet and application EC2 instance
  - الإنترنت access via Internet Gateway

- **VPC B (Database Layer)**
  - CIDR: `192.168.0.0/24`
  - Contains private subnet and database EC2 instance

- **VPC Peering Connection**
  - Enables private communication between both VPCs

---

## ⚙️ Implementation (Terraform)

All infrastructure is provisioned using a **single Terraform file**, which automates:

- VPC creation (both networks)
- Subnet configuration
- Internet Gateway setup (for App VPC)
- Route tables and routing rules
- Security groups (SSH & MySQL access)
- EC2 instance deployment
- VPC Peering connection
- Inter-VPC routing

---

## 🔐 Security Configuration

- SSH (port 22) allowed to Application instance
- MySQL (port 3306) allowed only from Application VPC to Database VPC
- Database instance is not publicly accessible

---

## 🚀 How to Run

```bash
terraform init
terraform plan
terraform apply
```

---

## 🔍 Verification Steps

1. SSH into the Application EC2 instance
2. Connect to the Database instance using private IP
3. Test connectivity (e.g., ping or MySQL connection)

---

## 📊 Outcome

- Successfully established secure communication between two isolated VPCs
- Demonstrated real-world **multi-tier architecture design**
- Automated AWS infrastructure using Terraform

---

## 🧠 Key Learnings

- VPC design and CIDR planning
- VPC Peering concepts and limitations
- Route table configuration
- Security group best practices
- Infrastructure as Code (IaC) using Terraform

---

## ⚠️ Notes

- Replace `key_name` with your AWS key pair
- Update AMI ID based on your AWS region if needed
- Connectivity testing is performed manually after deployment

---

## 📌 Conclusion

This lab showcases how Terraform can fully automate AWS networking tasks and implement a secure, scalable architecture using VPC Peering.
