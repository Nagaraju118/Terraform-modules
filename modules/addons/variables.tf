variable "cluster_name" {
  type = string
}

variable "cluster_endpoint" {
  type = string
}

variable "cluster_certificate_authority_data" {
  type = string
}

variable "oidc_provider_arn" {
  type = string
}

variable "oidc_url" {
  type = string
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

# Feature toggles
variable "aws_lb_controller_enabled" {
  type    = bool
  default = true
}

variable "cluster_autoscaler_enabled" {
  type    = bool
  default = true
}

variable "ebs_csi_enabled" {
  type    = bool
  default = true
}

variable "metrics_server_enabled" {
  type    = bool
  default = true
}

variable "externaldns_enabled" {
  type    = bool
  default = true
}

# Service account names
variable "alb_service_account" {
  type    = string
  default = "aws-load-balancer-controller"
}

variable "autoscaler_service_account" {
  type    = string
  default = "cluster-autoscaler"
}

variable "ebs_service_account" {
  type    = string
  default = "ebs-csi-controller-sa"
}

variable "externaldns_service_account" {
  type    = string
  default = "external-dns"
}

# Extra helm values
variable "alb_extra_values" {
  type    = map(any)
  default = {}
}

variable "autoscaler_extra_values" {
  type    = map(any)
  default = {}
}

variable "ebs_extra_values" {
  type    = map(any)
  default = {}
}

variable "metrics_extra_values" {
  type    = map(any)
  default = {}
}

variable "externaldns_extra_values" {
  type    = map(any)
  default = {}
}
variable "tags" {
  type    = map(string)
  default = {}
}
variable "vpc_id" {
  type = string
}
