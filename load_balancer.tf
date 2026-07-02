resource "aws_lb" "external_alb" {
  name               = "student-sms-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.public_az_a.id, aws_subnet.public_az_b.id]
  tags               = { Name = "SMS-Application-Load-Balancer" }
}

resource "aws_lb_target_group" "app_target_group" {
  name     = "sms-app-target-pool"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.student_sms_vpc.id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    port                = "80"
    interval            = 15 # Accelerated health check checks for faster staging
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.external_alb.arn
  port              = "80"
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_target_group.arn
  }
}

resource "aws_lb_target_group_attachment" "app_attachment_a" {
  target_group_arn = aws_lb_target_group.app_target_group.arn
  target_id        = aws_instance.app_server_a.id
  port             = 80
}
