resource "aws_eks_cluster" "this" {
  name     = var.cluster_name
  version  = var.cluster_version
  role_arn = aws_iam_role.eks_cluster_role.arn

  vpc_config {
    subnet_ids              = var.private_subnet_ids
    endpoint_public_access  = true
    endpoint_private_access = true
    public_access_cidrs             = ["0.0.0.0/0"]
    
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator"]
  tags                      = var.tags
}

# -----------------------------------------------
# FIXED OIDC PROVIDER (WORKS IN 2025)
# -----------------------------------------------

  # AWS EKS ALWAYS uses this CA thumbprint
 
