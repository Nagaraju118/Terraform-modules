output "alb_irsa_role_arn" {
  value = var.aws_lb_controller_enabled ? aws_iam_role.alb[0].arn : ""
}

output "autoscaler_irsa_role_arn" {
  value = var.cluster_autoscaler_enabled ? aws_iam_role.autoscaler[0].arn : ""
}

output "ebs_irsa_role_arn" {
  value = var.ebs_csi_enabled ? aws_iam_role.ebs[0].arn : ""
}

output "externaldns_irsa_role_arn" {
  value = var.externaldns_enabled ? aws_iam_role.externaldns[0].arn : ""
}
