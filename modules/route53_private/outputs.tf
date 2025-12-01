output "private_zone_id" {
  value = data.aws_route53_zone.private.zone_id
}

output "private_zone_name" {
  value = data.aws_route53_zone.private.name
}

output "rds_record_fqdn" {
  value = try(aws_route53_record.rds[0].fqdn, "")
}

output "redis_record_fqdn" {
  value = try(aws_route53_record.redis[0].fqdn, "")
}

output "app_record_fqdn" {
  value = try(aws_route53_record.app[0].fqdn, "")
}
