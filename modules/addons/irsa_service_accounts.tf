# modules/addons/irsa_service_accounts.tf
resource "kubernetes_service_account" "alb" {
  metadata {
    name      = var.alb_service_account
    namespace = "kube-system"
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.alb[0].arn
    }
  }
}

resource "kubernetes_service_account" "ebs" {
  metadata {
    name      = var.ebs_service_account
    namespace = "kube-system"
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.ebs[0].arn
    }
  }
}
