Focuses on building a customized, high-availability virtual network and launching compute resources.

VPC Architecture: Provisions a customized VPC (10.0.0.0/16) spanning multiple Availability Zones.

Networking Components:

Subnets: Deploying both Public and Private subnets for tiered security.

Gateways: Configuring an Internet Gateway for public access and a NAT Gateway to provide internet connectivity for private resources.

Routing: Managing Route Tables to direct traffic via appropriate gateways.

Security & Compute:

Security Groups: Implementing a virtual firewall to permit HTTP traffic on Port 80.

EC2 Automation: Launching an Amazon Linux 2023 instance with a User Data script to automatically install Apache, PHP, and a web application upon boot.
