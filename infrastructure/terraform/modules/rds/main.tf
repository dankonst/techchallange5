resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-postgresql"
  subnet_ids = var.subnet_ids

  tags = {
    Name = "${var.name_prefix}-postgresql"
  }
}

resource "aws_security_group" "postgresql" {
  name_prefix = "${var.name_prefix}-postgresql-"
  description = "Acesso privado aos bancos PostgreSQL da SolidaryTech"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-postgresql"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "postgresql" {
  for_each = var.allowed_security_group_ids

  security_group_id            = aws_security_group.postgresql.id
  referenced_security_group_id = each.value
  description                  = "PostgreSQL a partir dos workloads EKS"
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "postgresql" {
  security_group_id = aws_security_group.postgresql.id
  description       = "Respostas para conexoes estabelecidas"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_db_instance" "this" {
  for_each = var.databases

  identifier = "${var.name_prefix}-${each.key}"

  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  db_name  = each.value.database_name
  username = each.value.master_username
  port     = 5432

  manage_master_user_password = true

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.postgresql.id]
  publicly_accessible    = false
  multi_az               = var.multi_az

  backup_retention_period = var.backup_retention_period
  backup_window           = "03:00-04:00"
  maintenance_window      = "sun:04:30-sun:05:30"
  copy_tags_to_snapshot   = true

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : (
    "${var.name_prefix}-${each.key}-final"
  )

  auto_minor_version_upgrade      = true
  enabled_cloudwatch_logs_exports = ["postgresql"]
  performance_insights_enabled    = var.performance_insights_enabled

  tags = {
    Name    = "${var.name_prefix}-${each.key}"
    Service = "${each.key}-service"
  }
}
