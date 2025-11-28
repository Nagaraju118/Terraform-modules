locals {
  name = "${var.name_prefix}-dr-sns-${var.environment}"
}

resource "aws_sns_topic" "alerts" {
  name = "${local.name}-alerts"
  tags = var.tags
}

resource "aws_sns_topic" "rds" {
  name = "${local.name}-rds"
  tags = var.tags
}

resource "aws_sns_topic" "asg" {
  name = "${local.name}-asg"
  tags = var.tags
}
