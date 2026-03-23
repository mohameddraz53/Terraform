# --- HEAD COMMENT: LAB 6 - ELASTIC LOAD BALANCING & AUTO SCALING ---
# This script automates the creation of a Golden AMI, an Application Load Balancer,
# and an Auto Scaling Group with Target Tracking policies to handle dynamic load.

provider "aws" {
  region = "us-east-1"
}

# --- TASK 1: CREATE AMI FROM RUNNING INSTANCE ---
# In a real Terraform workflow, you would use 'aws_ami_from_instance'.
# This captures the state of Web Server 1 for use in the Auto Scaling Group.
resource "aws_ami_from_instance" "web_server_ami" {
  name               = "WebServerAMI"
  source_instance_id = "i-xxxxxxxxxxxxxxxxx" # Replace with Web Server 1 ID
}

# --- TASK 2: LOAD BALANCER SETUP ---
# Create the Target Group first (where traffic is sent).
resource "aws_lb_target_group" "lab_tg" {
  name     = "LabGroup"
  port     = 80
  protocol = "HTTP"
  vpc_id   = "vpc-xxxxxxxxxxxxxxxxx" # Replace with Lab VPC ID
  
  health_check {
    path = "/"
  }
}

# Create the Application Load Balancer (ALB).
resource "aws_lb" "lab_alb" {
  name               = "LabELB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = ["sg-xxxxxxxxxxxxxxxxx"] # Replace with Web Security Group ID
  subnets            = ["subnet-111", "subnet-222"] # Replace with Public Subnets 1 & 2

  tags = { Name = "LabELB" }
}

# Create the Listener to route traffic from the ALB to the Target Group.
resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.lab_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.lab_tg.arn
  }
}

# --- TASK 3: LAUNCH TEMPLATE & AUTO SCALING GROUP ---
# Launch Template defines WHAT to launch (AMI, Instance Type, SG).
resource "aws_launch_template" "lab_config" {
  name_prefix   = "LabConfig"
  image_id      = aws_ami_from_instance.web_server_ami.id
  instance_type = "t2.micro"
  key_name      = "vockey"

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = ["sg-xxxxxxxxxxxxxxxxx"] # Web Security Group
  }

  monitoring {
    enabled = true # Detailed CloudWatch monitoring
  }
}

# Auto Scaling Group defines WHERE and HOW MANY to launch.
resource "aws_autoscaling_group" "lab_asg" {
  name                = "Lab Auto Scaling Group"
  vpc_zone_identifier = ["subnet-333", "subnet-444"] # Replace with Private Subnets 1 & 2
  target_group_arns   = [aws_lb_target_group.lab_tg.arn]
  
  desired_capacity    = 2
  min_size            = 2
  max_size            = 6

  launch_template {
    id      = aws_launch_template.lab_config.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "Lab Instance"
    propagate_at_launch = true
  }
}

# --- TASK 3: SCALING POLICY ---
# Target Tracking Policy maintains average CPU at 60%.
resource "aws_autoscaling_policy" "lab_scaling_policy" {
  name                   = "LabScalingPolicy"
  autoscaling_group_name = aws_autoscaling_group.lab_asg.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 60.0
  }
}

# --- OUTPUTS ---
output "alb_dns_name" {
  value = aws_lb.lab_alb.dns_name
}