provider "aws" {
  region = "us-east-1"
}

#############################################
# 1. IAM ROLES & POLICIES (Task 1)
#############################################

# Role for salesAnalysisReport
resource "aws_iam_role" "report_role" {
  name = "salesAnalysisReportRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

# Attach required policies to Report Role
resource "aws_iam_role_policy_attachment" "report_attach" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonSNSFullAccess",
    "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess",
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole",
    "arn:aws:iam::aws:policy/service-role/AWSLambdaRole"
  ])
  role       = aws_iam_role.report_role.name
  policy_arn = each.value
}

# Role for Data Extractor (DE)
resource "aws_iam_role" "de_role" {
  name = "salesAnalysisReportDERole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "de_attach" {
  for_each = toset([
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole",
    "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
  ])
  role       = aws_iam_role.de_role.name
  policy_arn = each.value
}

#############################################
# 2. LAMBDA LAYER (Task 2.1)
#############################################

resource "aws_lambda_layer_version" "pymysql_layer" {
  filename            = "pymysql-0.9.3.zip"
  layer_name          = "pymysqlLibrary"
  compatible_runtimes = ["python3.8"]
  description         = "PyMySQL 0.9.3 library modules"
}

#############################################
# 3. LAMBDA FUNCTION (Task 2.2 - 2.5)
#############################################

# Data lookup for existing VPC resources
# 1. Data lookup for VPC
data "aws_vpc" "cafe_vpc" {
  filter {
    name   = "tag:Name"
    values = ["*MomPopCafeVPC*", "Cafe VPC"] # Tries both common lab names
  }
}

# 2. Data lookup for Subnet
data "aws_subnet" "public_subnet" {
  vpc_id = data.aws_vpc.cafe_vpc.id
  filter {
    name   = "tag:Name"
    values = ["*Public Subnet 1*", "*Public*"]
  }
}

# 3. Data lookup for Security Group
data "aws_security_group" "cafe_sg" {
  vpc_id = data.aws_vpc.cafe_vpc.id
  filter {
    name   = "tag:Name"
    values = ["*MomPopCafeSecurityGroup*", "*CafeSG*"]
  }
}

resource "aws_lambda_function" "data_extractor" {
  filename      = "salesAnalysisReportDataExtractor.zip"
  function_name = "salesAnalysisReportDataExtractor"
  role          = aws_iam_role.de_role.arn
  handler       = "salesAnalysisReportDataExtractor.lambda_handler"
  runtime       = "python3.8"
  timeout       = 30 # Increased to prevent the timeout error seen in Task 3.2

  layers = [aws_lambda_layer_version.pymysql_layer.arn]

  vpc_config {
    subnet_ids         = [data.aws_subnet.public_subnet.id]
    security_group_ids = [data.aws_security_group.cafe_sg.id]
  }
}

#############################################
# 4. SECURITY GROUP FIX (Task 3.3)
#############################################

# DevOps fix: Automatically open port 3306 for the Lambda to reach the DB
resource "aws_security_group_rule" "allow_mysql" {
  type              = "ingress"
  from_port         = 3306
  to_port           = 3306
  protocol          = "tcp"
  security_group_id = data.aws_security_group.cafe_sg.id
  source_security_group_id = data.aws_security_group.cafe_sg.id 
  # Self-referencing allows members of the same SG to talk over 3306
}

#############################################
# 5. SNS NOTIFICATIONS (Task 4)
#############################################

resource "aws_sns_topic" "sales_report_topic" {
  name         = "salesAnalysisReportTopic"
  display_name = "SARTopic"
}

resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.sales_report_topic.arn
  protocol  = "email"
  endpoint  = "your-email@example.com" # Replace with your email
}