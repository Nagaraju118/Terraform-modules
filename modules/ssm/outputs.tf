output "ssm_parameters" {
  value = {
    for k, v in aws_ssm_parameter.this :
    k => v.arn
  }
}
