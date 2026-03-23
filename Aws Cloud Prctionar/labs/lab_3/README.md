## Lab 3: Introduction to Amazon EC2

# Objective: Manage the full lifecycle of a compute instance, including monitoring, scaling, and protection.

Instance Lifecycle: Launched a web server with Termination Protection and Stop Protection (disable_api_stop) to prevent accidental data loss or downtime.

Security Groups: Modified stateful firewall rules (Security Groups) in real-time to transition from a locked-down state to allowing public HTTP (Port 80) access.

Vertical Scaling: Demonstrated how to resize an instance (e.g., moving from t2.micro to t2.small) and modify Elastic Block Store (EBS) volume sizes (increasing from 8 GiB to 10 GiB) to meet changing workload demands.

Monitoring: Leveraged Amazon CloudWatch metrics and system logs to troubleshoot and verify the health of the instance.
