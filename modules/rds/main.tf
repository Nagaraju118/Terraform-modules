#########################################
# RDS PASSWORD (Stored in SecretsManager)
#########################################

resource "random_password" "db" {
  length  = 16
  special = false
}

resource "aws_secretsmanager_secret" "db" {
  name = "${var.name_prefix}-db-password-${var.environment}"

  recovery_window_in_days = 30    # Prevent accidental deletion problems
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id     = aws_secretsmanager_secret.db.id
  secret_string = random_password.db.result
}


#########################################
# DB SUBNET GROUP
#########################################

resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-db-subnet-${var.environment}"
  subnet_ids = var.private_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db-subnet-${var.environment}"
  })
}


#########################################
# DB SECURITY GROUP
#########################################

resource "aws_security_group" "db_sg" {
  name   = "${var.name_prefix}-db-sg-${var.environment}"
  vpc_id = var.vpc_id

  ingress {
  description     = "Allow App to DB"
  from_port       = 3306
  to_port         = 3306
  protocol        = "tcp"
  security_groups = [var.app_security_group_id]
}


  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}


#########################################
# MYSQL RDS INSTANCE
#########################################

resource "aws_db_instance" "mysql" {
  identifier               = "${var.name_prefix}-mysql-${var.environment}"
  engine                   = "mysql"
  engine_version           = var.engine_version
  instance_class           = var.instance_class

  allocated_storage        = var.allocated_storage
  db_subnet_group_name     = aws_db_subnet_group.this.name
  vpc_security_group_ids   = [aws_security_group.db_sg.id]

  username                 = var.db_username
  password                 = random_password.db.result

  skip_final_snapshot      = true
  storage_type             = "gp3"

  # Multi-AZ disabled for DR cost optimization
  multi_az                 = false

  publicly_accessible      = false

  deletion_protection      = false

  tags = var.tags
}
