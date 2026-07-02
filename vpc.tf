resource "aws_vpc" "student_sms_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = { Name = "Student-SMS-VPC" }
}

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

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.student_sms_vpc.id
  tags   = { Name = "SMS-Internet-Gateway" }
}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_az_a.id
  tags          = { Name = "SMS-NAT-Gateway" }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.student_sms_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "SMS-Public-Route-Table" }
}

resource "aws_route_table_association" "public_a_assoc" {
  subnet_id      = aws_subnet.public_az_a.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_b_assoc" {
  subnet_id      = aws_subnet.public_az_b.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.student_sms_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw.id
  }
  tags = { Name = "SMS-Private-Route-Table" }
}

resource "aws_route_table_association" "private_a_assoc" {
  subnet_id      = aws_subnet.private_app_az_a.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "private_b_assoc" {
  subnet_id      = aws_subnet.private_app_az_b.id
  route_table_id = aws_route_table.private_rt.id
}
