resource "aws_route_table" "public" {
  vpc_id = var.vpc_id

  tags = merge(var.tags, {
    Name = "public-rt"
  })
}

resource "aws_route" "public_route" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = var.igw_id
}

resource "aws_route_table_association" "public_assoc" {
  for_each = {
    for idx, subnet in var.public_subnet_ids :
    idx => subnet
  }

  subnet_id      = each.value
  route_table_id = aws_route_table.public.id
}


# -----------------------------
# PRIVATE ROUTE TABLES
# -----------------------------
resource "aws_route_table" "private" {
  for_each = {
    for idx, subnet in var.private_subnet_ids :
    idx => subnet
  }

  vpc_id = var.vpc_id

  tags = merge(var.tags, {
    Name = "private-rt-${each.key}"
  })
}

resource "aws_route" "private_route" {
  for_each = aws_route_table.private

  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = var.nat_gateway_ids[tonumber(each.key)]
}

resource "aws_route_table_association" "private_assoc" {
  for_each = {
    for idx, subnet in var.private_subnet_ids :
    idx => subnet
  }

  subnet_id      = each.value
  route_table_id = aws_route_table.private[each.key].id
}
