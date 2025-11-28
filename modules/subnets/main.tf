variable "name_prefix" { type = string }
variable "vpc_id" { type = string }
variable "azs" { type = list(string) }
variable "public_subnet_cidrs" { type = list(string) }
variable "private_subnet_cidrs" { type = list(string) }
variable "environment" { type = string }
variable "tags" { type = map(string) }

locals { name = "${var.name_prefix}-dr-subnets-${var.environment}" }

resource "aws_subnet" "public" {
  for_each = { for idx, cidr in var.public_subnet_cidrs : idx => cidr }
  vpc_id            = var.vpc_id
  cidr_block        = each.value
  availability_zone = var.azs[each.key % length(var.azs)]
  map_public_ip_on_launch = true
  tags = merge(var.tags, { Name = "${local.name}-public-${each.key}" })
}

resource "aws_subnet" "private" {
  for_each = { for idx, cidr in var.private_subnet_cidrs : idx => cidr }
  vpc_id            = var.vpc_id
  cidr_block        = each.value
  availability_zone = var.azs[each.key % length(var.azs)]
  tags = merge(var.tags, { Name = "${local.name}-private-${each.key}" })
}

output "public_subnet_ids" { value = [for s in aws_subnet.public : s.id] }
output "private_subnet_ids" { value = [for s in aws_subnet.private : s.id] }
