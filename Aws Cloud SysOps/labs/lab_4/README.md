## Objective: Design and implement a custom network topology that enforces security through logical isolation of resources.

Manual VPC Construction: Bypassed automated wizards to manually define the IPv4 CIDR block (10.0.0.0/16) and DNS settings, providing granular control over the network environment.

Subnet Segmentation:

Public Subnet: Configured with map_public_ip_on_launch to host internet-facing resources like Bastion hosts.

Private Subnet: Isolated from direct internet access, intended for sensitive backend workloads.

Edge Connectivity: Deployed an Internet Gateway (IGW) to provide a target for internet-bound traffic in public route tables.

Secure Egress (Outbound Only): Provisioned an Elastic IP (EIP) and a NAT Gateway. This architecture allows instances in the private subnet to download patches and software from the internet while remaining invisible to external inbound probes.

Routing Logic:

Created a Public Route Table pointing 0.0.0.0/0 to the IGW.

Created a Private Route Table pointing 0.0.0.0/0 to the NAT Gateway, ensuring a strictly controlled exit path for private traffic.

Bastion Host Implementation: Planned for a secure entry point into the private network, allowing administrators to "jump" from the public subnet to the private subnet via SSH.

# 💡 DevOps Insight

In a production environment, your database would only live in that Private Subnet. The NAT Gateway is the "one-way door" that keeps your data safe while still allowing your servers to stay updated. Using Terraform here is particularly powerful because it prevents the common human error of accidentally attaching an Internet Gateway to a private subnet.
