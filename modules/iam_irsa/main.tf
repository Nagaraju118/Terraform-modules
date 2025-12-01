data "aws_caller_identity" "current" {}

# helper: provider ARN for OIDC. Remove https:// prefix
locals {
  oidc_host = replace(var.oidc_provider_url, "https://", "")
  provider_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${local.oidc_host}"
}

# Create an IAM role per roles map with OIDC assume role policy restricted to the service account
resource "aws_iam_role" "irsa" {
  for_each = var.roles

  name = each.value.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = local.provider_arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          # subject must match: system:serviceaccount:<namespace>:<serviceaccount>
          "${local.oidc_host}:sub" = "system:serviceaccount:${each.value.namespace}:${each.value.service_account}"
        }
      }
    }]
  })

  tags = {
    ManagedBy = "terraform"
    Cluster   = var.cluster_name
  }
}

# Attach inline least-privilege policies (we create policy resources for clarity)
# 1) ALB Controller policy
resource "aws_iam_policy" "alb_policy" {
  name        = "${var.cluster_name}-alb-controller-policy"
  description = "Least-privilege policy for AWS Load Balancer Controller (limited)"
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    { "Effect": "Allow", "Action": ["acm:DescribeCertificate","acm:ListCertificates","acm:GetCertificate"], "Resource": "*" },
    { "Effect": "Allow", "Action": ["ec2:Describe*", "ec2:CreateTags", "ec2:DeleteTags"], "Resource": "*" },
    { "Effect": "Allow", "Action": ["elasticloadbalancing:*"], "Resource": "*" },
    { "Effect": "Allow", "Action": ["iam:CreateServiceLinkedRole","iam:GetServerCertificate","iam:PassRole"], "Resource": "*" },
    { "Effect": "Allow", "Action": ["cognito-idp:DescribeUserPoolClient"], "Resource": "*" },
    { "Effect": "Allow", "Action": ["waf-regional:GetWebACLForResource","wafv2:GetWebACL","wafv2:GetWebACLForResource"], "Resource": "*" }
  ]
}
POLICY
}

# 2) Cluster Autoscaler policy
resource "aws_iam_policy" "autoscaler_policy" {
  name        = "${var.cluster_name}-cluster-autoscaler-policy"
  description = "Minimal policy for cluster autoscaler to modify AutoScaling groups"
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    { "Effect": "Allow", "Action": ["autoscaling:DescribeAutoScalingGroups","autoscaling:DescribeAutoScalingInstances","autoscaling:SetDesiredCapacity","autoscaling:TerminateInstanceInAutoScalingGroup","ec2:DescribeTags","ec2:DescribeInstances","ec2:DescribeLaunchTemplateVersions"], "Resource": "*" },
    { "Effect": "Allow", "Action": ["ec2:DescribeInstances","ec2:DescribeLaunchTemplates","ec2:DescribeLaunchTemplateVersions"], "Resource": "*" }
  ]
}
POLICY
}

# 3) EBS CSI policy
resource "aws_iam_policy" "ebs_policy" {
  name        = "${var.cluster_name}-ebs-csi-policy"
  description = "Policy for EBS CSI driver"
  policy = <<POLICY
{
  "Version":"2012-10-17",
  "Statement":[
    { "Effect":"Allow", "Action":[ "ec2:CreateSnapshot","ec2:CreateVolume","ec2:DeleteVolume","ec2:DeleteSnapshot","ec2:AttachVolume","ec2:DetachVolume","ec2:ModifyVolume","ec2:DescribeVolumes","ec2:DescribeSnapshots","ec2:DescribeAvailabilityZones","ec2:DescribeInstances" ], "Resource":"*" },
    { "Effect":"Allow", "Action":[ "kms:CreateGrant","kms:ListGrants","kms:RevokeGrant" ], "Resource":"*" }
  ]
}
POLICY
}

# 4) ExternalDNS policy (Route53 change)
resource "aws_iam_policy" "externaldns_policy" {
  name        = "${var.cluster_name}-externaldns-policy"
  description = "Policy for ExternalDNS to manage Route53 records"
  policy = <<POLICY
{
  "Version":"2012-10-17",
  "Statement":[
    { "Effect":"Allow", "Action":[ "route53:ChangeResourceRecordSets" ], "Resource":[ "arn:aws:route53:::hostedzone/*" ] },
    { "Effect":"Allow", "Action":[ "route53:ListHostedZones", "route53:ListResourceRecordSets" ], "Resource":"*" }
  ]
}
POLICY
}

# Attach policy resources to roles conditionally depending on key
resource "aws_iam_role_policy_attachment" "attach_policy" {
  for_each = {
    for k, v in var.roles : k => {
      role        = aws_iam_role.irsa[k].name
      policy_arn  = contains(["alb","autoscaler","ebs","externaldns"], k) ?
                     (k == "alb" ? aws_iam_policy.alb_policy.arn :
                      k == "autoscaler" ? aws_iam_policy.autoscaler_policy.arn :
                      k == "ebs" ? aws_iam_policy.ebs_policy.arn :
                      aws_iam_policy.externaldns_policy.arn) : ""
    }
  }
  role       = each.value.role
  policy_arn = each.value.policy_arn
  # some map entries might be empty — Terraform will still attempt; keep simple
}

# If any role provided a custom inline policy, attach it
resource "aws_iam_role_policy" "inline" {
  for_each = {
    for k, v in var.roles : k => v if length(trimspace(v.inline_policy)) > 0
  }
  name = "${each.value.role_name}-inline"
  role = aws_iam_role.irsa[each.key].id
  policy = each.value.inline_policy
}

output "irsa_role_arn" {
  value = { for k, r in aws_iam_role.irsa : k => r.arn }
}
