resource "helm_release" "externaldns" {
  count      = var.externaldns_enabled ? 1 : 0
  name       = "external-dns"
  repository = "https://kubernetes-sigs.github.io/external-dns/"
  chart      = "external-dns"
  namespace  = "kube-system"

  values = [
    yamlencode(merge({
      provider = "aws"
      policy   = "sync"
      txtOwnerId = var.cluster_name
      serviceAccount = {
        create = true
        name   = var.externaldns_service_account
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.externaldns[0].arn
        }
      }
    }, var.externaldns_extra_values))
  ]
}
