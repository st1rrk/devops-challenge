terraform {
  required_version = ">= 1.12.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region                      = var.region
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}


# 1. Create a VPC (our private network)
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "intern-task-vpc"
  }
}

# 2. Create a subnet inside the VPC
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "intern-task-public-subnet"
  }
}

# 3. Create an Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "intern-task-igw"
  }
}

# 4. Create a route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "intern-task-public-route-table"
  }
}

# 5. Associate the route table with the subnet
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}


# 6. Create a Security Group (cloud firewall)
resource "aws_security_group" "app" {
  name        = "intern-task-security-group"
  description = "Allow SSH from my IP and application traffic"
  vpc_id      = aws_vpc.main.id

  # Ingress 1: Allow SSH from my IP only
  ingress {
    description = "SSH access from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  # Ingress 2: Allow application traffic from anywhere
  ingress {
    description = "Allow application traffic"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Egress: Allow all outgoing traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "intern-task-security-group"
  }
}

locals {
  dockerfile_b64 = base64encode(file("${path.module}/../../intern-task-app/Dockerfile"))
  app_py_b64     = base64encode(file("${path.module}/../../intern-task-app/app/app.py"))
}


# 7. Create an EC2 instance (our virtual server)
resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  user_data_replace_on_change = false

  user_data = templatefile("${path.module}/user-data.tftpl", {
    app_port       = var.app_port
    ssh_cidr       = var.ssh_cidr
    ssh_public_key = var.ssh_public_key
    dockerfile_b64 = local.dockerfile_b64
    app_py_b64     = local.app_py_b64
  })

  tags = {
    Name = "intern-task-app"
  }
}