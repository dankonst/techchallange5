locals {
  oidc_hostpath = replace(var.oidc_provider_url, "https://", "")
  workload_roles = {
    donation = {
      service_account = var.donation_service_account_name
      service         = "donation-service"
    }
    ngo = {
      service_account = var.ngo_service_account_name
      service         = "ngo-service"
    }
    volunteer = {
      service_account = var.volunteer_service_account_name
      service         = "volunteer-service"
    }
  }
}

data "aws_iam_policy_document" "workload_assume_role" {
  for_each = local.workload_roles

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_hostpath}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_hostpath}:sub"
      values   = ["system:serviceaccount:${var.kubernetes_namespace}:${each.value.service_account}"]
    }
  }
}

resource "aws_iam_role" "workload" {
  for_each = local.workload_roles

  name               = "${var.name_prefix}-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.workload_assume_role[each.key].json

  tags = {
    Service = each.value.service
  }
}

data "aws_iam_policy_document" "donation" {
  statement {
    sid       = "PublishDonationEvents"
    effect    = "Allow"
    actions   = ["sqs:SendMessage"]
    resources = [var.sqs_queue_arn]
  }

  dynamic "statement" {
    for_each = length(var.donation_secret_arns) > 0 ? [1] : []

    content {
      sid       = "ReadDonationDatabaseSecret"
      effect    = "Allow"
      actions   = ["secretsmanager:GetSecretValue"]
      resources = var.donation_secret_arns
    }
  }
}

resource "aws_iam_role_policy" "donation" {
  name   = "donation-runtime"
  role   = aws_iam_role.workload["donation"].id
  policy = data.aws_iam_policy_document.donation.json
}

data "aws_iam_policy_document" "volunteer" {
  statement {
    sid    = "UseVolunteerTable"
    effect = "Allow"
    actions = [
      "dynamodb:DescribeTable",
      "dynamodb:PutItem",
      "dynamodb:Scan",
    ]
    resources = [var.dynamodb_table_arn]
  }
}

resource "aws_iam_role_policy" "volunteer" {
  name   = "volunteer-runtime"
  role   = aws_iam_role.workload["volunteer"].id
  policy = data.aws_iam_policy_document.volunteer.json
}

data "aws_iam_policy_document" "ngo" {
  statement {
    sid       = "ReadNgoDatabaseSecret"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = var.ngo_secret_arns
  }
}

resource "aws_iam_role_policy" "ngo" {
  count = length(var.ngo_secret_arns) > 0 ? 1 : 0

  name   = "ngo-runtime"
  role   = aws_iam_role.workload["ngo"].id
  policy = data.aws_iam_policy_document.ngo.json
}
