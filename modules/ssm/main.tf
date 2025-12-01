locals {
  prefix = "${var.name_prefix}-${var.environment}"
}

resource "aws_ssm_parameter" "this" {
  for_each = var.parameters

  name        = "/${local.prefix}/${each.key}"
  description = try(each.value.description, "")
  type        = each.value.type
  value       = each.value.value
  tier        = try(each.value.tier, "Standard")
  overwrite   = true

  tags = merge(
    var.tags,
    {
      "Name"    = "${local.prefix}-ssm-${each.key}"
      "Project" = var.tags["Project"]
      "Owner"   = var.tags["Owner"]
    }
  )
}
