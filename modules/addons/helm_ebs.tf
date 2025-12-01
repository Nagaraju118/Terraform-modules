resource "helm_release" "ebs_csi" {
  provider   = helm
  count      = var.ebs_csi_enabled ? 1 : 0

  name       = "aws-ebs-csi-driver"
  namespace  = "kube-system"
  repository = "https://kubernetes-sigs.github.io/aws-ebs-csi-driver"
  chart      = "aws-ebs-csi-driver"

  depends_on = [
    kubernetes_service_account.ebs,
    aws_iam_role.ebs,
    var.cluster_endpoint,
    var.cluster_certificate_authority_data
  ]

  values = [
    yamlencode(merge({
      controller = {
        serviceAccount = {
          create = false
          name   = var.ebs_service_account
        }
      }
    }, var.ebs_extra_values))
  ]
}
