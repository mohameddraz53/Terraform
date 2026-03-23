#!/bin/bash

# 1. Get the new RDS Endpoint from Terraform
RDS_ENDPOINT=$(terraform output -raw rds_endpoint)

# 2. Export the local database from the EC2 instance
# (Assuming you are running this from the CLI host or Web Server)
echo "Exporting local database..."
mysqldump -u root -pPassword123 cafedb > backup.sql

# 3. Import the data into the new RDS instance
echo "Importing data to RDS: $RDS_ENDPOINT"
mysql -u admin -pCafePassword123 -h $RDS_ENDPOINT cafedb < backup.sql

# 4. Update the Application Configuration
# This replaces the localhost entry with the RDS Endpoint in the PHP config
echo "Updating application config..."
sed -i "s/localhost/$RDS_ENDPOINT/g" /var/www/html/db-config.php

echo "Migration Complete!"