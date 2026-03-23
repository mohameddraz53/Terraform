## Objective: Implement serverless automation to manage AWS resources based on time-based triggers, reducing operational overhead and costs.

Serverless Execution: Created a Lambda function (myStopinator) using Python 3.11. This allows for code execution without provisioning or managing underlying servers.

Event-Driven Scheduling: Integrated Amazon EventBridge to act as a scheduler. By using a rate(1 minute) expression, the function mimics a traditional cron job to automate repetitive tasks.

Boto3 SDK Integration: Utilized the AWS SDK for Python (Boto3) to interact with the EC2 API, specifically calling the stop_instances method to enforce resource states.

Identity & Access: Applied an IAM Execution Role (myStopinatorRole) to the function, ensuring it has the specific permissions required to modify EC2 instances while maintaining security boundaries.

Resource Monitoring: Used the Lambda Monitor tab to track invocation counts and success rates, verifying the automated lifecycle of the target instance.