variable "name_prefix" {
  type = string
}

variable "resource_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "tags" {
  type = map(string)
}

locals {
  name = "${var.name_prefix}-dr-${var.resource_name}-${var.environment}"
}

resource "aws_kms_key" "this" {
  description         = "${local.name} master key"
  enable_key_rotation = true
  tags                = var.tags
}

output "kms_key_arn" {
  value = aws_kms_key.this.arn
}

output "kms_key_id" {
  value = aws_kms_key.this.key_id
}
