output "app_sg_id" {
  value = aws_security_group.app.id
}

output "alb_sg_id" {
  value = aws_security_group.alb.id
}

output "ssh_sg_id" {
  value = aws_security_group.ssh.id
}
