output "sns_alerts_arn" {
  value = aws_sns_topic.alerts.arn
}

output "sns_rds_arn" {
  value = aws_sns_topic.rds.arn
}

output "sns_asg_arn" {
  value = aws_sns_topic.asg.arn
}
output "sns_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
