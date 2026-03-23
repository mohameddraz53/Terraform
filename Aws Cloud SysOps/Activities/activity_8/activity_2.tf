# --- HEAD COMMENT: AWS ELASTIC BEANSTALK PaaS DEPLOYMENT ---
# This script automates the creation of an Elastic Beanstalk Application 
# and Environment, simulating the deployment of a Tomcat web application.

provider "aws" {
  region = "us-east-1"
}

# --- TASK 2: S3 BUCKET FOR APPLICATION CODE ---
# Elastic Beanstalk requires the application code (.zip) to be stored in S3.
resource "aws_s3_bucket" "app_bucket" {
  bucket = "my-beanstalk-deploy-bucket-draz"
}

resource "aws_s3_object" "app_code" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "tomcat.zip"
  source = "tomcat.zip" # This is the file downloaded in Task 2
}

# --- TASK 2: ELASTIC BEANSTALK APPLICATION ---
# Logical container for your environment and versions.
resource "aws_elastic_beanstalk_application" "t_app" {
  name        = "MySampleApp"
  description = "Sample Tomcat Application"
}

# Create an Application Version (linking the S3 code to the App).
resource "aws_elastic_beanstalk_application_version" "v1" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.t_app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_code.id
}

# --- TASK 1 & 3: ELASTIC BEANSTALK ENVIRONMENT ---
# This is where AWS actually provisions the EC2, ASG, and Load Balancer.
resource "aws_elastic_beanstalk_environment" "t_env" {
  name                = "Sample-env"
  application         = aws_elastic_beanstalk_application.t_app.name
  solution_stack_name = "64bit Amazon Linux 2023 v5.1.1 running Tomcat 10 Corretto 17"
  version_label       = aws_elastic_beanstalk_application_version.v1.name

  # --- TASK 3: INFRASTRUCTURE SETTINGS ---
  # Beanstalk uses "settings" to configure the underlying EC2/ASG/VPC.
  
  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "InstanceType"
    value     = "t2.micro"
  }

  setting {
    namespace = "aws:autoscaling:asg"
    name      = "MinSize"
    value     = "2" # As observed in Task 18/19
  }

  setting {
    namespace = "aws:autoscaling:asg"
    name      = "MaxSize"
    value     = "6" # As observed in Task 19
  }

  setting {
    namespace = "aws:elb:loadbalancer"
    name      = "CrossZone"
    value     = "true"
  }
}

# --- OUTPUTS ---
output "eb_url" {
  description = "The Domain URL to access your application (Task 12)"
  value       = aws_elastic_beanstalk_environment.t_env.endpoint_url
}