resource "aws_instance" "app_server_a" {
  ami                  = "ami-0c7217cdde317cfec" # Generic Amazon Linux v3
  instance_type        = "t3.micro"
  subnet_id            = aws_subnet.private_app_az_a.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  iam_instance_profile = "LabInstanceProfile"

  # ROCK-SOLID STATIC DEPLOYMENT ENGINE (Bypasses Flask framework db crash constraints)
  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd git
              systemctl start httpd
              systemctl enable httpd
              
              cd /tmp
              git clone https://github.com
              
              cp /tmp/DatabaseSecAssignment/templates/login.html /var/www/html/index.html
              cp /tmp/DatabaseSecAssignment/templates/admin_dashboard.html /var/www/html/admin_dashboard.html
              cp /tmp/DatabaseSecAssignment/templates/student_dashboard.html /var/www/html/student_dashboard.html
              cp /tmp/DatabaseSecAssignment/templates/register.html /var/www/html/register.html
              
              chmod -R 755 /var/www/html/
              EOF

  depends_on = [
    aws_nat_gateway.nat_gw,
    aws_route_table_association.private_a_assoc,
    aws_route_table_association.public_a_assoc
  ]

  tags = { Name = "SMS-App-Server-A" }
}

resource "aws_db_subnet_group" "db_subnets" {
  name       = "sms-db-subnet-group"
  subnet_ids = [aws_subnet.isolated_db_az_a.id, aws_subnet.isolated_db_az_b.id]
}

resource "aws_db_instance" "secure_database" {
  allocated_storage      = 20
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  db_name                = "studentsmsdb"
  username               = "dbadmin"
  password               = "ProtectedSecurePass2026!"
  db_subnet_group_name   = aws_db_subnet_group.db_subnets.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  skip_final_snapshot    = true
  multi_az              = false
  storage_encrypted     = true
}
