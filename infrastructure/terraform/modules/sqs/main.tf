resource "aws_sqs_queue" "dlq" {
  name                      = "${var.name_prefix}-donations-dlq"
  message_retention_seconds = var.dlq_message_retention_seconds
  sqs_managed_sse_enabled   = true

  tags = {
    Service = "donation-service"
    Queue   = "dead-letter"
  }
}

resource "aws_sqs_queue" "donations" {
  name                       = "${var.name_prefix}-donations"
  message_retention_seconds  = var.message_retention_seconds
  visibility_timeout_seconds = var.visibility_timeout_seconds
  sqs_managed_sse_enabled    = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = var.max_receive_count
  })

  tags = {
    Service = "donation-service"
    Queue   = "primary"
  }
}

resource "aws_sqs_queue_redrive_allow_policy" "dlq" {
  queue_url = aws_sqs_queue.dlq.id
  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.donations.arn]
  })
}

data "aws_iam_policy_document" "secure_transport" {
  for_each = {
    donations = aws_sqs_queue.donations.arn
    dlq       = aws_sqs_queue.dlq.arn
  }

  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    actions   = ["sqs:*"]
    resources = [each.value]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_sqs_queue_policy" "secure_transport" {
  for_each = data.aws_iam_policy_document.secure_transport

  queue_url = each.key == "donations" ? aws_sqs_queue.donations.id : aws_sqs_queue.dlq.id
  policy    = each.value.json
}
