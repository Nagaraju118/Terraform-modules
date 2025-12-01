###############################################
# USE EXISTING PRIVATE HOSTED ZONE
###############################################
data "aws_route53_zone" "private" {
  name         = "${var.domain_name}."
  private_zone = true
}

###############################################
# RDS Record
###############################################
resource "aws_route53_record" "rds" {
  count   = var.create_db_record ? 1 : 0
  zone_id = data.aws_route53_zone.private.zone_id
  name    = "${var.db_record_name}.${data.aws_route53_zone.private.name}"
  type    = "CNAME"
  ttl     = 60
  records = [var.rds_endpoint]
}

###############################################
# Redis Record
###############################################
resource "aws_route53_record" "redis" {
  count   = var.create_redis_record ? 1 : 0
  zone_id = data.aws_route53_zone.private.zone_id
  name    = "${var.redis_record_name}.${data.aws_route53_zone.private.name}"

  type    = "CNAME"
  ttl     = 60
  records = [var.redis_endpoint]
}


###############################################
# App Record (points to ALB DNS name)
###############################################
resource "aws_route53_record" "app" {
  count   = var.create_app_record ? 1 : 0
  zone_id = data.aws_route53_zone.private.zone_id
  name    = "${var.app_record_name}.${data.aws_route53_zone.private.name}"
  type    = "CNAME"
  ttl     = 60
  records = [var.app_endpoint]
}
