locals {
  prefix = "${var.name}-${var.environment}"
}

resource "aws_elasticache_subnet_group" "this" {
  name       = "${local.prefix}-redis-subnet"
  subnet_ids = var.private_subnet_ids

  tags = var.tags
}

resource "aws_elasticache_parameter_group" "this" {
  name   = "${local.prefix}-redis-params"
  family = "redis7"

  tags = var.tags
}

resource "aws_elasticache_replication_group" "this" {
  replication_group_id          = "${local.prefix}-redis"
  description                   = "Redis for ${var.name}"
  engine                        = "redis"
  engine_version                = "7.0"
  node_type                     = var.node_type
  num_cache_clusters            = var.cluster_nodes
  automatic_failover_enabled    = true
  multi_az_enabled              = true
  parameter_group_name          = aws_elasticache_parameter_group.this.name
  subnet_group_name             = aws_elasticache_subnet_group.this.name
  security_group_ids            = [var.security_group_id]
  at_rest_encryption_enabled    = true
  transit_encryption_enabled    = true
  maintenance_window            = "sun:23:00-mon:01:30"
  port                          = 6379

  tags = var.tags
}
