output "cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "EKS API Server endpoint"
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_certificate_authority_data" {
  description = "Cluster CA used for Kubernetes API authentication"
  value       = aws_eks_cluster.this.certificate_authority[0].data
}

# OIDC issuer URL (required for IRSA)
output "oidc_url" {
  description = "Issuer URL for IAM OIDC Provider"
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}


