locals {
  oidc_host = trimsuffix(replace(var.oidc_url, "https://", ""), "/")
}

#############################################
# ALB IRSA
#############################################

data "aws_iam_policy_document" "alb_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }
    actions = ["sts:AssumeRoleWithWebIdentity"]
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_host}:sub"
      values   = ["system:serviceaccount:kube-system:${var.alb_service_account}"]
    }
  }
}

resource "aws_iam_role" "alb" {
  count              = var.aws_lb_controller_enabled ? 1 : 0
  name               = "${var.cluster_name}-alb-irsa"
  assume_role_policy = data.aws_iam_policy_document.alb_assume.json
}

#############################################
# AUTOSCALER IRSA
#############################################

data "aws_iam_policy_document" "autoscaler_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }
    actions = ["sts:AssumeRoleWithWebIdentity"]
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_host}:sub"
      values   = ["system:serviceaccount:kube-system:${var.autoscaler_service_account}"]
    }
  }
}

resource "aws_iam_role" "autoscaler" {
  count              = var.cluster_autoscaler_enabled ? 1 : 0
  name               = "${var.cluster_name}-autoscaler-irsa"
  assume_role_policy = data.aws_iam_policy_document.autoscaler_assume.json
}

#############################################
# EBS CSI IRSA
#############################################

data "aws_iam_policy_document" "ebs_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }
    actions = ["sts:AssumeRoleWithWebIdentity"]
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_host}:sub"
      values   = ["system:serviceaccount:kube-system:${var.ebs_service_account}"]
    }
  }
}

resource "aws_iam_role" "ebs" {
  count              = var.ebs_csi_enabled ? 1 : 0
  name               = "${var.cluster_name}-ebs-irsa"
  assume_role_policy = data.aws_iam_policy_document.ebs_assume.json
}

#############################################
# ExternalDNS IRSA
#############################################

data "aws_iam_policy_document" "externaldns_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }
    actions = ["sts:AssumeRoleWithWebIdentity"]
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_host}:sub"
      values   = ["system:serviceaccount:kube-system:${var.externaldns_service_account}"]
    }
  }
}

resource "aws_iam_role" "externaldns" {
  count              = var.externaldns_enabled ? 1 : 0
  name               = "${var.cluster_name}-externaldns-irsa"
  assume_role_policy = data.aws_iam_policy_document.externaldns_assume.json
}
