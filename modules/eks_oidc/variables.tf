variable "cluster_oidc_issuer" {
  type        = string
  description = "OIDC issuer URL from the EKS cluster"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags to apply to the OIDC provider"
}
