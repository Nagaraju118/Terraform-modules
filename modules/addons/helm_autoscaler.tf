resource "helm_release" "autoscaler" {
  count      = var.cluster_autoscaler_enabled ? 1 : 0
  name       = "cluster-autoscaler"
  repository = "https://kubernetes.github.io/autoscaler"
  chart      = "cluster-autoscaler"
  namespace  = "kube-system"

  values = [
    yamlencode(merge({
      autoDiscovery = {
        clusterName = var.cluster_name
      }
      awsRegion = var.region
      serviceAccount = {
        create = true
        name   = var.autoscaler_service_account
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.autoscaler[0].arn
        }
      }
    }, var.autoscaler_extra_values))
  ]
}
