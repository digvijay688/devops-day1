terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

# -----------------------------
# VPC
# -----------------------------
resource "aws_vpc" "MY_VPC" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "Devops_VPC"
  }
}

# -----------------------------
# Subnets
# -----------------------------
resource "aws_subnet" "main1" {
  vpc_id                  = aws_vpc.MY_VPC.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "Devops_SUB1"
  }
}

resource "aws_subnet" "main2" {
  vpc_id            = aws_vpc.MY_VPC.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "ap-south-1b"

  tags = {
    Name = "Devops_SUB2"
  }
}

resource "aws_subnet" "main3" {
  vpc_id            = aws_vpc.MY_VPC.id
  cidr_block        = "10.0.3.0/27"
  availability_zone = "ap-south-1c"

  tags = {
    Name = "Devops_SUB3"
  }
}

# -----------------------------
# Internet Gateway
# -----------------------------
resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.MY_VPC.id

  tags = {
    Name = "Devops_IGW"
  }
}

# -----------------------------
# Route Table
# -----------------------------
resource "aws_route_table" "main_rt" {
  vpc_id = aws_vpc.MY_VPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_igw.id
  }

  tags = {
    Name = "Devops_RT"
  }
}

# Route Table Associations
resource "aws_route_table_association" "rt1" {
  subnet_id      = aws_subnet.main1.id
  route_table_id = aws_route_table.main_rt.id
}

resource "aws_route_table_association" "rt2" {
  subnet_id      = aws_subnet.main2.id
  route_table_id = aws_route_table.main_rt.id
}

resource "aws_route_table_association" "rt3" {
  subnet_id      = aws_subnet.main3.id
  route_table_id = aws_route_table.main_rt.id
}

# -----------------------------
# Security Group
# -----------------------------
resource "aws_security_group" "newsec" {
  name        = "automation_security"
  description = "Security group for EC2"
  vpc_id      = aws_vpc.MY_VPC.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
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

# -----------------------------
# Key Pair (IMPORTANT)
# -----------------------------
resource "aws_key_pair" "ec2_key" {
  key_name   = "digvijay25"
  public_key = file("ec2_key.pub")
}

# -----------------------------
# EC2 Instance
# -----------------------------
resource "aws_instance" "myec2" {
  ami                    = "ami-019715e0d74f695be" # Amazon Linux (ap-south-1)
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.main1.id
  vpc_security_group_ids = [aws_security_group.newsec.id]
  key_name               = aws_key_pair.ec2_key.key_name

  user_data = <<-EOF
              #!/bin/bash
              sudo apt update -y
              sudo apt install nginx -y
              systemctl start nginx
              systemctl enable nginx
              echo "<h1>DevOps Task Completed</h1>" > /usr/share/nginx/html/index.html
              EOF

  tags = {
    Name = "Devops_instance"
  }
}

# -----------------------------
# Output
# -----------------------------
output "public_ip" {
  value = aws_instance.myec2.public_ip
}