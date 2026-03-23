provider "aws" {
  region = "us-east-1"
}

############################
# VPC (default usage)
############################

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

############################
# IAM Role for EC2
############################

resource "aws_iam_role" "ec2_role" {
  name = "cloudwatch-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Effect = "Allow"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "cw" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "profile" {
  name = "cw-agent-profile"
  role = aws_iam_role.ec2_role.name
}

############################
# Security Group
############################

resource "aws_security_group" "web_sg" {
  name   = "web-sg"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

############################
# SNS Topic
############################

resource "aws_sns_topic" "alerts" {
  name = "Default_CloudWatch_Alarms_Topic"
}

############################
# CloudWatch Log Groups
############################

resource "aws_cloudwatch_log_group" "access" {
  name = "HttpAccessLog"
}

resource "aws_cloudwatch_log_group" "error" {
  name = "HttpErrorLog"
}

############################
# EC2 Web Server
############################

resource "aws_instance" "web_server" {

  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  subnet_id = data.aws_subnets.default.ids[0]

  vpc_security_group_ids = [aws_security_group.web_sg.id]

  iam_instance_profile = aws_iam_instance_profile.profile.name

  tags = {
    Name    = "WebServer"
    project = "lab-monitoring"
  }


}

############################
# CloudWatch Alarm
############################

resource "aws_cloudwatch_metric_alarm" "cpu_alarm" {

  alarm_name          = "HighCPUAlarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "60"
  statistic           = "Average"
  threshold           = "70"

  alarm_description = "Alarm when CPU exceeds 70%"

  dimensions = {
    InstanceId = aws_instance.web_server.id
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}

############################
# EventBridge Rule
############################

resource "aws_cloudwatch_event_rule" "instance_state" {
  name = "Instance_Stopped_Terminated"

  event_pattern = jsonencode({
    source = ["aws.ec2"]
    detail-type = ["EC2 Instance State-change Notification"]
    detail = {
      state = ["stopped", "terminated"]
    }
  })
}

resource "aws_cloudwatch_event_target" "sns" {
  rule      = aws_cloudwatch_event_rule.instance_state.name
  target_id = "SendToSNS"
  arn       = aws_sns_topic.alerts.arn
}