locals {
  name = "${var.name_prefix}-dr-sg-${var.environment}"
}

# --------------------------------------------------------
# SSH Security Group
# --------------------------------------------------------
resource "aws_security_group" "ssh" {
  name        = "${local.name}-ssh"
  description = "Allow SSH access"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # replace with corporate IPs in production
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${local.name}-ssh"
  })
}

# --------------------------------------------------------
# ALB Security Group
# --------------------------------------------------------
resource "aws_security_group" "alb" {
  name        = "${local.name}-alb"
  description = "Allow HTTP and HTTPS to ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${local.name}-alb"
  })
}

# --------------------------------------------------------
# APP Security Group (ALB → App instances)
# --------------------------------------------------------
resource "aws_security_group" "app" {
  name        = "${local.name}-app"
  description = "Allow ALB to access APP instances"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow ALB HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    security_groups = [
      aws_security_group.alb.id
    ]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${local.name}-app"
  })
}

# --------------------------------------------------------
# Outputs
# --------------------------------------------------------
