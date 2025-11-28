variable "name_prefix" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "environment" { type = string }
variable "tags" { type = map(string) }

locals { name = "${var.name_prefix}-dr-nat-${var.environment}" }

resource "aws_eip" "nat" {
  for_each = { for idx, id in var.public_subnet_ids : idx => id }
  tags = merge(var.tags, { Name = "${local.name}-eip-${each.key}" })
}

resource "aws_nat_gateway" "this" {
  for_each = { for idx, id in var.public_subnet_ids : idx => id }
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = each.value
  tags = merge(var.tags, { Name = "${local.name}-${each.key}" })
  depends_on = [aws_eip.nat]
}

output "nat_gateway_ids" { value = [for ng in aws_nat_gateway.this : ng.id] }
