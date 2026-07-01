# Outer Network Container
resource "aws_vpc" "student_sms_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "Student-SMS-VPC"
  }
}

# Public Subnets for perimeter resources
resource "aws_subnet" "public_az_a" {
  vpc_id            = aws_vpc.student_sms_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "Public-Subnet-A" }
}

resource "aws_subnet" "public_az_b" {
  vpc_id            = aws_vpc.student_sms_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
  tags              = { Name = "Public-Subnet-B" }
}

# Private App Subnets for core compute engine
resource "aws_subnet" "private_app_az_a" {
  vpc_id            = aws_vpc.student_sms_vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "Private-App-Subnet-A" }
}

resource "aws_subnet" "private_app_az_b" {
  vpc_id            = aws_vpc.student_sms_vpc.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "us-east-1b"
  tags              = { Name = "Private-App-Subnet-B" }
}

# Isolated Database Subnets (No route out)
resource "aws_subnet" "isolated_db_az_a" {
  vpc_id            = aws_vpc.student_sms_vpc.id
  cidr_block        = "10.0.5.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "Isolated-DB-Subnet-A" }
}

resource "aws_subnet" "isolated_db_az_b" {
  vpc_id            = aws_vpc.student_sms_vpc.id
  cidr_block        = "10.0.6.0/24"
  availability_zone = "us-east-1b"
  tags              = { Name = "Isolated-DB-Subnet-B" }
}

# Perimeter Edge Gateways
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.student_sms_vpc.id
  tags   = { Name = "SMS-Internet-Gateway" }
}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_az_a.id # Lives securely in public tier
  tags          = { Name = "SMS-NAT-Gateway" }
}
