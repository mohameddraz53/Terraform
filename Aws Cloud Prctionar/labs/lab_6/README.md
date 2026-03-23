## Objective: Build a self-healing, elastic infrastructure that automatically adapts to traffic changes while maintaining high availability.

Golden Image Creation: Generated a custom Amazon Machine Image (AMI) from a configured web server to ensure consistent deployments across the Auto Scaling group.

Traffic Management: Deployed an Application Load Balancer (ALB) to distribute incoming HTTP traffic across multiple Availability Zones, ensuring fault tolerance.

Dynamic Scaling:

Implemented a Launch Template to standardize instance configurations.

Configured an Auto Scaling Group (ASG) to manage a fleet of instances with a dynamic range of 2 to 6 units.

Automated Performance Optimization:

Applied a Target Tracking Scaling Policy based on average CPU utilization.

Integrated CloudWatch Alarms to trigger scale-out events during high-load scenarios (simulated via load tests).

Security & Isolation: Positioned the application instances in Private Subnets, allowing access only through the Load Balancer in the Public Subnets, following cloud security best practices.

# 💡 DevOps Insight

    In this lab, you move from "Pets" to "Cattle." By terminating Web Server 1, you prove that the individual instance no longer matters—the Auto Scaling Group and     the AMI ensure the application remains alive regardless of any single failure.
