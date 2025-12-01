variable "name_prefix" { type = string }
variable "environment" { type = string }
variable "tags"        { type = map(string) }

locals {
  logging_bucket = "${var.name_prefix}-dr-logging-${var.environment}"
  config_bucket  = "${var.name_prefix}-dr-config-${var.environment}"
}

resource "aws_s3_bucket" "logging" {
  bucket = local.logging_bucket
  force_destroy = true
  tags   = var.tags
}

resource "aws_s3_bucket" "config" {
  bucket = local.config_bucket
  force_destroy = true
  tags   = var.tags
}

output "logging_bucket_name" { value = aws_s3_bucket.logging.bucket }
output "config_bucket_name"  { value = aws_s3_bucket.config.bucket }
