## Objective: Simplify application deployment by using an orchestration service that automates capacity provisioning, load balancing, and auto-scaling.

PaaS Orchestration: Leveraged Elastic Beanstalk to manage the complexity of the underlying stack. Instead of manually configuring servers, you simply "Upload and Deploy" the application code.

Infrastructure-as-a-Service (IaaS) Visibility: While Beanstalk automates the setup, it maintains transparency. Exploring the EC2 Console revealed the actual resources created: an Auto Scaling Group, a Load Balancer, and multiple EC2 Instances.

Application Lifecycle:

Identified the Health Status monitoring system (Ok, Warning, Degraded).

Demonstrated an In-place Deployment by updating the application version with a tomcat.zip source file.

Dynamic Configuration: Reviewed how scaling limits (2 to 6 instances) and security groups can be modified via the Beanstalk Configuration menu without manually touching the underlying Auto Scaling group.

Monitoring & Health: Utilized the integrated Monitoring Tab to visualize performance metrics and traffic patterns for the entire environment.

# 💡 DevOps Insight

    Elastic Beanstalk is the "easy button" for developers. The most powerful part of this lab is seeing that Beanstalk doesn't hide the infrastructure—it just   manages it for you. If your application grows and you need more control, you can still find those specific EC2 instances and Load Balancers in their respective consoles.
