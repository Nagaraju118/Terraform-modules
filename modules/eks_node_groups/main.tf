resource "aws_eks_node_group" "this" {
  cluster_name    = var.cluster_name
  node_group_name = var.node_group_name
  node_role_arn   = aws_iam_role.node_role.arn
  subnet_ids      = var.subnet_ids

  scaling_config {
    desired_size = var.desired_size
    min_size     = var.min_size
    max_size     = var.max_size
  }

  instance_types = var.instance_types
  tags = var.tags
}
output "node_group_name" { value = aws_eks_node_group.this.node_group_name }
output "node_group_arn"  { value = aws_eks_node_group.this.arn }
