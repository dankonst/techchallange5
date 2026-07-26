resource "aws_cloudwatch_log_group" "services" {
  for_each = var.service_names

  name              = "/solidarytech/${var.name_prefix}/${each.value}"
  retention_in_days = var.retention_days

  tags = {
    Service = each.value
  }
}
