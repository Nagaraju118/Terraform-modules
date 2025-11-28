locals {
  name = "${var.name_prefix}-dr-backup-${var.environment}"
}

resource "aws_backup_vault" "this" {
  name = "${local.name}-vault"

  tags = var.tags
}

resource "aws_backup_plan" "this" {
  name = "${local.name}-plan"

  rule {
    rule_name         = "${local.name}-daily"
    target_vault_name = aws_backup_vault.this.name
    schedule          = "cron(0 18 * * ? *)" # 6:00 PM UTC daily
    lifecycle {
      delete_after = 30  # 30 days retention
    }
  }

  tags = var.tags
}

resource "aws_backup_selection" "this" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "${local.name}-selection"
  plan_id      = aws_backup_plan.this.id

  resources = var.resource_arn_list
}

# IAM role for AWS Backup
resource "aws_iam_role" "backup_role" {
  name = "${local.name}-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "backup.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.backup_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}
