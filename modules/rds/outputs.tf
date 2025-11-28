output "rds_identifier" {
  value = aws_db_instance.mysql.id
}

output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
}

output "db_sg_id" {
  value = aws_security_group.db_sg.id
}
