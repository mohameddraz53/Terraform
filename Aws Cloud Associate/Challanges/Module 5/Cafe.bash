#############################################
# Manual Steps Required (Not Terraform)
#############################################
#!/bin/bash

# The following steps must be done manually inside the EC2 instance
# (Cloud9 terminal or SSH):

# 1. Ensure you are in the project root (where package.json is)
cd ~/environment/

# 2. Install the specific libraries listed in your imports
npm install aws-cdk-lib constructs

# 3. Clean the TypeScript cache
rm -rf node_modules package-lock.json && npm install

# 1. Install LAMP stack
sudo chkconfig httpd on
sudo service httpd start
sudo systemctl enable mariadb
sudo service mariadb start

# 2. Download application code
wget https://aws-tc-largeobjects.s3.../setup.zip
unzip setup.zip
wget .../db.zip
unzip db.zip
wget .../cafe.zip
unzip cafe.zip -d /var/www/html/

## 3. Install AWS PHP SDK
wget https://docs.aws.amazon.com/aws-sdk-php/v3/download/aws.zip
unzip aws -d /var/www/html/cafe/

## 4. Configure database
./set-root-password.sh
./create-db.sh

## 5. Configure PHP timezone
sudo sed -i '2i date.timezone = "America/New_York"' /etc/php.ini
sudo service httpd restart

## 6. Create SSH key
ssh-keygen -t rsa -f ~/.ssh/id_rsa
cat ~/.ssh/id_rsa.pub >> ~/.ssh/authorized_keys

## 7. Configure Secrets Manager parameters
./set-app-parameters.sh

## 8. Verify website
http://<public-ip>/cafe