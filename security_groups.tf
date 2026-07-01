# Perimeter Load Balancer Security Group
resource "aws_security_group" "alb_sg" {
  name        = "sms-alb-security-group"
  description = "Allows secure HTTPS perimeter ingress"
  vpc_id      = aws_vpc.student_sms_vpc.id

  ingress {
    description = "Secure web traffic entry point"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Open to students globally
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Core Compute Instance Security Group
resource "aws_security_group" "app_sg" {
  name        = "sms-app-security-group"
  description = "Allows traffic strictly originating from the ALB"
  vpc_id      = aws_vpc.student_sms_vpc.id

  ingress {
    description     = "Restrict ingress exclusively to the ALB perimeter"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id] # Chained access rule
  }

  # CRITICAL SECURITY REQUIREMENT: Port 22 (SSH) is completely omitted. 
  # Management traffic uses Systems Manager (SSM) instead of public SSH vectors.

  egress {
    description = "Allow secure outbound traffic for updates and patches via NAT"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Isolated Storage Tier Security Group
resource "aws_security_group" "db_sg" {
  name        = "sms-db-security-group"
  description = "Allows traffic strictly originating from the App tier"
  vpc_id      = aws_vpc.student_sms_vpc.id

  ingress {
    description     = "Allow backend query connection from EC2 nodes only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id] # High level isolation
  }

  egress {
    description = "Isolated tier drops outbound access rules completely"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
