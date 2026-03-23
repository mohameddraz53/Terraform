# --- HEAD COMMENT: DYNAMIC AUTO SCALING & LOAD BALANCING ---
# This script automates the creation of a "Golden AMI" via CLI simulation,
# sets up an Application Load Balancer, and configures Target Tracking 
# Scaling policies to manage a fleet of web servers.

provider "aws" {
  region = "us-east-1"
}

# --- TASK 1: CREATE CUSTOM AMI (CLI SIMULATION) ---
# Represents the process of taking a snapshot of a configured instance.
resource "aws_ami_from_instance" "web_server_ami" {
  name               = "WebServer"
  source_instance_id = "i-xxxxxxxxxxxxxxxxx" # ID of WebServerBaseImage
}

# --- TASK 2: APPLICATION LOAD BALANCER ---
# The entry point for all web traffic.
resource "aws_lb" "web_lb" {
  name               = "webserverloadbalancer"
  internal           = false
  load_balancer_type = "application"
  security_groups    = ["sg-HTTPAccess-id"] # HTTPAccess SG
  subnets            = ["subnet-public-1", "subnet-public-2"]

  tags = { Name = "webserverloadbalancer" }
}

# Target Group with fast health checks (Task 40)
resource "aws_lb_target_group" "web_tg" {
  name     = "webserver-app"
  port     = 80
  protocol = "HTTP"
  vpc_id   = "vpc-lab-vpc-id"

  health_check {
    path                = "/index.php"
    healthy_threshold   = 2
    interval            = 10 # 10-second checks for fast failover
  }
}

resource "aws_lb_listener" "web_listener" {
  load_balancer_arn = aws_lb.web_lb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}

# --- TASK 2: LAUNCH TEMPLATE ---
# Defines the blueprint for new instances (Task 46-54).
resource "aws_launch_template" "web_lt" {
  name_prefix   = "WebServerLaunchTemplate"
  image_id      = aws_ami_from_instance.web_server_ami.id
  instance_type = "t2.micro"

  network_interfaces {
    security_groups = ["sg-HTTPAccess-id"]
  }

  monitoring {
    enabled = true # Detailed CloudWatch monitoring for fast scaling
  }
}

# --- TASK 2: AUTO SCALING GROUP & POLICY ---
# Manages the fleet size based on CPU load (Task 56-72).
resource "aws_autoscaling_group" "web_asg" {
  name                = "WebServersASGroup"
  vpc_zone_identifier = ["subnet-private-1", "subnet-private-2"]
  target_group_arns   = [aws_lb_target_group.web_tg.arn]
  
  desired_capacity    = 2
  min_size            = 2
  max_size            = 4

  launch_template {
    id      = aws_launch_template.web_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "WebApp"
    propagate_at_launch = true
  }
}

# Target Tracking Scaling Policy (Task 67)
resource "aws_autoscaling_policy" "cpu_scaling" {
  name                   = "MyScalingPolicy"
  autoscaling_group_name = aws_autoscaling_group.web_asg.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 45.0 # Scale out when average CPU > 45%
  }
}

# --- OUTPUTS ---
output "load_balancer_dns" {
  value = aws_lb.web_lb.dns_name
}