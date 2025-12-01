locals {
  name = "${var.name_prefix}-${var.environment}-ecr"
}

resource "aws_ecr_repository" "repo" {
  name                 = local.name
  image_scanning_configuration {
    scan_on_push = var.image_scanning_configuration.scan_on_push
  }
  encryption_configuration {
    encryption_type = var.encryption_enabled ? "AES256" : "NONE"
  }

  tags = merge(var.tags, {
    Name = local.name
  })
}

# Optional: lifecycle policy to keep images under control
resource "aws_ecr_lifecycle_policy" "cleanup" {
  repository = aws_ecr_repository.repo.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images older than 30 days"
        selection = {
          tagStatus = "untagged"
          countType = "sinceImagePushed"
          countUnit = "days"
          countNumber = 30
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
