## Objective: Build a self-scaling web architecture that maintains application availability and performance while optimizing costs through automatic capacity adjustment.

Golden Image Workflow: Used the AWS CLI to capture a "Golden AMI" from a pre-configured instance. This ensures that every new instance launched by the Auto Scaling group contains the same web application and security patches.

High Availability Traffic Routing: Deployed an Application Load Balancer (ALB) across multiple Availability Zones. This provides a single DNS entry point while distributing load and ensuring traffic is only sent to "Healthy" instances.

Automated Infrastructure blueprint: Created a Launch Template to standardize instance deployment, incorporating Detailed CloudWatch Monitoring to allow the system to react to load spikes in near real-time.

Dynamic Fleet Management: Configured an Auto Scaling Group (ASG) to maintain a fleet size between 2 and 4 instances. The group is set to scale out automatically if the average CPU utilization exceeds 45%.

Stress Testing & Verification: Simulated a production load spike using a "Start Stress" script. Verified that the system correctly detected the high CPU load and automatically provisioned a 3rd instance to maintain performance.

# 💡 DevOps Insight

The jump from 60% (standard) to 45% CPU target in this lab shows a "Performance-First" strategy. By setting a lower threshold and enabling Detailed Monitoring, you trade a small amount of cost for much faster responsiveness, ensuring that users never experience lag during a traffic surge.
