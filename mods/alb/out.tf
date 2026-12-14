output "target_group_arn" {
    description = ""
    value = aws_lb_target_group.ecs.arn
}


output alb_dns_name {
  description = "value"
  value = aws_lb.foo-app.dns_name
}

output "aws_lb_arn" {
  value = aws_lb.foo-app.arn
}