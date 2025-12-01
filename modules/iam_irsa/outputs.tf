output "irsa_roles" {
  value = aws_iam_role.irsa[*].arn
  description = "Map of IRSA role ARNs"
}
