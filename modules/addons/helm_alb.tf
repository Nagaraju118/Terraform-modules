resource "helm_release" "alb" {
  provider   = helm
  count      = var.aws_lb_controller_enabled ? 1 : 0

  name       = "aws-load-balancer-controller"
  namespace  = "kube-system"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"

  depends_on = [
    kubernetes_service_account.alb,
    aws_iam_role.alb,
    var.cluster_endpoint,
    var.cluster_certificate_authority_data
  ]

  values = [
    yamlencode(merge({
      clusterName = var.cluster_name
      region      = var.region
      vpcId = var.vpc_id
      # DO NOT let helm create service account; use the SA Terraform created
      serviceAccount = {
        create = false
        name   = var.alb_service_account
      }
    }, var.alb_extra_values))
  ]
}
