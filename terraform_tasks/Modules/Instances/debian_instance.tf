resource "aws_instance" "debian_instance" {
  ami                    = "ami-0b75f821522bcff85"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  tags = {
    Name = "HelloWorld"
  }
}


