# AWS Monitoring Lab – Terraform

This project implements **AWS Monitoring Infrastructure Lab** using Terraform.

## Resources Created

- EC2 Web Server
- CloudWatch Agent
- CloudWatch Log Groups
- CloudWatch Metrics
- CloudWatch Alarm
- SNS Topic for alerts
- EventBridge rule for instance state change
- IAM Role for CloudWatch and SSM

## Monitoring Features

The infrastructure monitors:

- HTTP access logs
- HTTP error logs
- CPU usage
- Memory usage

Alerts are triggered when:

- CPU usage exceeds 70%
- EC2 instance is stopped or terminated
