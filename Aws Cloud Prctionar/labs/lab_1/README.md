☁️ AWS Cloud Infrastructure & IaC (Terraform)
This repository contains configurations and documentation for foundational AWS cloud environments, transitioning from manual console management to automated deployment using Terraform.

🛠️ Lab 1: Identity and Access Management (IAM)
Focuses on the Principle of Least Privilege by managing user permissions and security credentials.

IAM Users & Groups: Created three distinct users (user-1, user-2, user-3) and assigned them to functional groups.
+1

Permissions Management:

Managed Policies: Applied AmazonS3ReadOnlyAccess and AmazonEC2ReadOnlyAccess to support roles.
+1

Inline Policies: Configured a specific policy for EC2-Admin to allow viewing, starting, and stopping instances.

Security Verification: Tested cross-service restrictions to ensure users could only perform actions authorized by their specific policies.
+1
