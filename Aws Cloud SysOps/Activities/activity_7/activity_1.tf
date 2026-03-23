# --- HEAD COMMENT: AWS LAMBDA & EVENT-DRIVEN AUTOMATION ---
# This script creates a serverless "Stopinator" that automatically 
# shuts down a specific EC2 instance every minute using EventBridge.

provider "aws" {
  region = "us-east-1"
}

# --- TASK 1: DATA SOURCES ---
# Fetch the pre-created IAM role and the target EC2 instance.
data "aws_iam_role" "stopinator_role" {
  name = "myStopinatorRole"
}

data "aws_instance" "target_instance" {
  filter {
    name   = "tag:Name"
    values = ["instance1"]
  }
}

# --- TASK 1 & 3: LAMBDA FUNCTION ---
# This defines the serverless function, the runtime, and the logic.
resource "aws_lambda_function" "stopinator" {
  function_name = "myStopinator"
  role          = data.aws_iam_role.stopinator_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python 3.11"

  # The Python code is defined inline for this lab.
  filename      = "lambda_function.zip" # In a real setup, you'd zip the code below.
  
  # Note: The code below uses the dynamic region and instance ID from data sources.
  source_code_hash = filebase64sha256("lambda_function.zip")
}

# Python Code Logic (for reference in your zip file):
# import boto3
# region = "us-east-1"
# instances = ["${data.aws_instance.target_instance.id}"]
# ec2 = boto3.client('ec2', region_name=region)
# def lambda_handler(event, context):
#     ec2.stop_instances(InstanceIds=instances)
#     print('stopped your instances: ' + str(instances))

# --- TASK 2: EVENTBRIDGE TRIGGER (CLOUDWATCH EVENTS) ---
# Creates a rule that acts like a 'cron' job to trigger the function.
resource "aws_cloudwatch_event_rule" "every_minute" {
  name                = "everyMinute"
  description         = "Triggers Lambda every minute"
  schedule_expression = "rate(1 minute)"
}

# Sets the Lambda function as the target for the EventBridge rule.
resource "aws_cloudwatch_event_target" "stop_instances_target" {
  rule      = aws_cloudwatch_event_rule.every_minute.name
  target_id = "SendToLambda"
  arn       = aws_lambda_function.stopinator.arn
}

# --- TASK 2: PERMISSIONS ---
# Allows EventBridge to actually call (invoke) the Lambda function.
resource "aws_lambda_permission" "allow_cloudwatch" {
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.stopinator.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.every_minute.arn
}