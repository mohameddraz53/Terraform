provider "aws" {
  region = "us-east-1"
}

resource "aws_security_group" "cafe_sg" {
  name = "cafeSG"

  ingress {
    from_port = 22
    to_port   = 22
    protocol  = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 80
    to_port   = 80
    protocol  = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "cafe_dev" {
  ami           = "<AMI_ID>"
  instance_type = "t2.micro"

  security_groups = [aws_security_group.cafe_sg.name]

  user_data = file("../scripts/install_cafe.sh")

  tags = {
    Name = "DevCafeServer"
  }
}