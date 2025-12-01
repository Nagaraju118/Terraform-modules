output "alb_arn" {
  value = aws_lb.alb.arn
}

output "alb_dns_name" {
  value = aws_lb.alb.dns_name
}

output "alb_zone_id" {
  value = aws_lb.alb.zone_id
}

output "asg_name" {
  value = aws_autoscaling_group.asg.name
}

output "target_group_arn" {
  value = aws_lb_target_group.tg.arn
}
