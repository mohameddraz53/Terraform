## Objective: Centralize operational data and automate management tasks across AWS resources without requiring direct remote access (SSH/RDP).

Fleet Visibility: Implemented SSM Inventory to automatically collect metadata from managed instances. This allows for auditing installed software and configurations directly from the AWS Console.

Agent-Based Orchestration: Utilized the SSM Agent installed on the EC2 instance to register it as a "Managed Instance," enabling secure communication with the AWS cloud backend.

Remote Automation: Executed a Run Command using a custom SSM Document (InstallDashboardApp). This demonstrated how to install complex software stacks (Apache, PHP, SDKs) across a fleet of servers simultaneously without manual login.

Centralized Configuration: Deployed SSM Parameter Store to manage application-level settings. By storing the /dashboard/show-beta-features key, the application can dynamically toggle features by querying the AWS API rather than hardcoding values.

Security & Compliance: Demonstrated how SSM acts as a secure "bastion-less" gateway, reducing the attack surface by eliminating the need for open SSH (Port 22) or RDP (Port 3389) ports.

# 💡 DevOps Insight

     Systems Manager is the secret to managing 1,000 servers as easily as one. In Task 21, you noticed the AWS CLI command—this is key. By using the CLI or Terraform, you can trigger updates across your entire global infrastructure with a single line of code, ensuring all servers stay compliant and updated.
