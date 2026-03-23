## 📝 README.md Summary: Lab 5

# Objective: Transition from local database management to an AWS-managed relational database solution for enhanced scalability and availability.

    Service Integration: Established a secure communication path between an EC2 web tier and an RDS backend using Security Group Referencing (allowing Port 3306  based on Source SG ID rather than IP).

    High Availability (HA): Deployed a Multi-AZ RDS Instance, which provides a primary DB and a synchronous standby in a different Availability Zone to ensure data durability and automatic failover.

    Managed Database Administration:

    Configured DB Subnet Groups to control the network placement of the database.

    Launched a MySQL engine using the Burstable db.t3.micro instance class.

    Application Connectivity: Successfully integrated a live PHP web application with the RDS endpoint, demonstrating the ability to perform CRUD (Create, Read,  Update, Delete) operations on a managed cloud database.

# 💡 DevOps Pro-Tip

    In Terraform, using security_groups = [data.aws_security_group.web_sg.id] inside an ingress rule is a best practice. It means you don't have to worry about the IP addresses of your web servers changing; as long as the instance has the "Web Security Group" attached, it can talk to the database.
