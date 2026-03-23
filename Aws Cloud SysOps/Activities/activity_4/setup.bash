#!/bin/bash
#############################################
# LAB STEP MAPPING (IMPORTANT)
#############################################


# Task 1 (Verify EC2 instances):
# Terraform creates BOTH instances automatically


# Task 2 (Health Check):
# aws_route53_health_check replaces manual console setup


# Task 3 (Route53 Records):
# aws_route53_record (PRIMARY + SECONDARY)


# Task 4 (DNS Test):
# Open: http://www.domain.com/mompopcafe


# Task 5 (Failover Test):
# Stop primary instance manually:
# aws ec2 stop-instances --instance-ids <id>


# Then refresh → traffic goes to secondary


# Email/SNS:
# Not included here (can be added if needed)