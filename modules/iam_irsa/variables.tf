variable "cluster_name" {
  type = string
}
variable "region" {
  type    = string
  default = "ap-south-1"
}
# OIDC provider issuer URL from your EKS module, e.g. "https://oidc.eks.ap-south-1.amazonaws.com/id/XXXXXXXX"
variable "oidc_provider_url" {
  type = string
  description = "EKS OIDC issuer URL (include https://)"
}
variable "roles" {
  type = map(object({
    namespace         = string
    service_account   = string
    role_name         = string
    inline_policy     = optional(string, "")
  }))
  description = "Map of roles to create. Keys are identifiers, values contain namespace/service_account/role_name/inline_policy."
  default = {
    alb = {
      namespace       = "kube-system"
      service_account = "aws-load-balancer-controller"
      role_name       = "go-niyo-alb-controller-irsa"
      inline_policy   = ""
    }
    autoscaler = {
      namespace       = "kube-system"
      service_account = "cluster-autoscaler"
      role_name       = "go-niyo-cluster-autoscaler-irsa"
      inline_policy   = ""
    }
    ebs = {
      namespace       = "kube-system"
      service_account = "ebs-csi-controller-sa"
      role_name       = "go-niyo-ebs-csi-irsa"
      inline_policy   = ""
    }
    externaldns = {
      namespace       = "kube-system"
      service_account = "external-dns"
      role_name       = "go-niyo-externaldns-irsa"
      inline_policy   = ""
    }
  }
}
