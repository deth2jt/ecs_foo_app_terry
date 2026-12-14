resource "aws_lb" "foo-app" {
    name                = "${var.name_prefix}-alb"
    load_balancer_type  = "application"
    subnets             = var.public_subnet_ids
    security_groups     = var.security_group_ids

    idle_timeout        = 60

    tags                = {
      Name              = "${var.name_prefix}" 
      Environment       = var.environment
    } 

}


resource "aws_lb_target_group" "ecs" {
  name        = "${var.name_prefix}-tg"
  port        = var.target_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    path = "/"
    protocol = "HTTP"
    port = "traffic-port"
    interval = 30

    timeout = 5
    healthy_threshold = 2
    unhealthy_threshold = 3
    matcher = "200"

  }
}


resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.foo-app.arn
  port              = 80
  protocol          = "HTTP"
  default_action { 
    type = "forward"
    target_group_arn = aws_lb_target_group.ecs.arn 
  }
}