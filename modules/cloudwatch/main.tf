locals {
  name = "${var.name_prefix}-dr-cw-${var.environment}"
}

# =======================================
# ALB 5XX Errors Alarm
# =======================================
resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name          = "${local.name}-alb-5xx"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "HTTPCode_ELB_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 10

  dimensions = {
    LoadBalancer = var.alb_arn
  }

  alarm_actions = [var.sns_topic_arn]

  tags = var.tags
}

# =======================================
# ASG Unhealthy Hosts Alarm
# =======================================
resource "aws_cloudwatch_metric_alarm" "asg_unhealthy" {
  alarm_name          = "${local.name}-asg-unhealthy"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "GroupUnhealthyInstances"
  namespace           = "AWS/AutoScaling"
  period              = 60
  statistic           = "Average"
  threshold           = 0

  dimensions = {
    AutoScalingGroupName = var.asg_name
  }

  alarm_actions = [var.sns_topic_arn]

  tags = var.tags
}

# =======================================
# RDS CPU Alarm
# =======================================
resource "aws_cloudwatch_metric_alarm" "rds_cpu" {
  alarm_name          = "${local.name}-rds-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    DBInstanceIdentifier = var.rds_identifier
  }

  alarm_actions = [var.sns_topic_arn]

  tags = var.tags
}
