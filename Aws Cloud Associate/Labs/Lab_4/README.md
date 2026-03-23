# Private Cross-VPC Connectivity (Peering)

## Project Overview

This project demonstrates how to connect two isolated VPCs (Lab VPC and Shared VPC) privately. This allows resources in different networks to communicate using private IP addresses.

## Key Features

- **Peering:** Established a connection between 10.0.0.0/16 and 10.5.0.0/16.
- **Routing:** Updated Route Tables in both VPCs to direct cross-network traffic through the peering connection.
- **Monitoring:** Enabled VPC Flow Logs for network traffic auditing and troubleshooting.

## Technologies Used

- **VPC Peering**
- **CloudWatch Logs** (for VPC Flow Logs)
- **AWS CLI** (for connectivity testing)

## Manual Verification (Task 3 & 4)

1. **Ping Test:** SSH into the App Server and ping the Private IP of the MySQL instance in the Shared VPC.
2. **Log Analysis:** Check CloudWatch Logs to verify 'ACCEPT' records for traffic moving across the peering link.
