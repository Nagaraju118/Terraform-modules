locals {
  prefix = "${var.name}-${var.environment}"
}

# --------------------------
# VPC
# --------------------------
resource "aws_vpc" "this" {
  cidr_block           = var.cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge({ Name = "${local.prefix}-vpc" }, var.tags)
}

# --------------------------
# INTERNET GATEWAY
# --------------------------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id
  tags   = merge({ Name = "${local.prefix}-igw" }, var.tags)
}

# --------------------------
# PUBLIC SUBNETS
# --------------------------
resource "aws_subnet" "public" {
  for_each = { for idx, cidr in var.public_subnet_cidrs : tostring(idx) => cidr }

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value
  availability_zone       = var.azs[tonumber(each.key)]
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "${local.prefix}-public-${each.key}"
  })
}

# --------------------------
# PRIVATE SUBNETS
# --------------------------
resource "aws_subnet" "private" {
  for_each = { for idx, cidr in var.private_subnet_cidrs : tostring(idx) => cidr }

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = var.azs[tonumber(each.key)]

  tags = merge(var.tags, {
    Name = "${local.prefix}-private-${each.key}"
  })
}

# --------------------------
# PUBLIC ROUTE TABLE
# --------------------------
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.this.id
  tags   = merge({ Name = "${local.prefix}-public-rt" }, var.tags)
}

resource "aws_route" "public_route" {
  route_table_id         = aws_route_table.public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_assoc" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public_rt.id
}

# --------------------------
# NAT EIP
# --------------------------
resource "aws_eip" "nat_eip" {
  for_each = aws_subnet.public

  tags = merge(var.tags, {
    Name = "${local.prefix}-nat-eip-${each.key}"
  })
}

# --------------------------
# NAT GATEWAY
# --------------------------
resource "aws_nat_gateway" "nat" {
  for_each      = aws_subnet.public
  allocation_id = aws_eip.nat_eip[each.key].id
  subnet_id     = each.value.id

  tags = merge(var.tags, {
    Name = "${local.prefix}-nat-${each.key}"
  })

  depends_on = [aws_internet_gateway.igw]
}

# --------------------------
# PRIVATE ROUTE TABLES
# --------------------------
resource "aws_route_table" "private_rt" {
  for_each = aws_subnet.private

  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${local.prefix}-private-rt-${each.key}"
  })
}

resource "aws_route" "private_default" {
  for_each = aws_subnet.private

  route_table_id         = aws_route_table.private_rt[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat[each.key].id
}

resource "aws_route_table_association" "private_assoc" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_rt[each.key].id
}
