output "ssh_sg" {
  value = aws_security_group.ssh.id
}

output "alb_sg" {
  value = aws_security_group.alb.id
}

output "app_sg" {
  value = aws_security_group.app.id
}
