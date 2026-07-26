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
  managed_workload_roles = {
    for key, config in local.workload_roles :
    key => config if !contains(keys(var.existing_role_arns), key)
  }
}

data "aws_iam_policy_document" "workload_assume_role" {
  for_each = local.managed_workload_roles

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
  for_each = local.managed_workload_roles

  name               = "${var.name_prefix}-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.workload_assume_role[each.key].json

  tags = {
    Service = each.value.service
  }
}

locals {
  workload_role_arns = merge(
    var.existing_role_arns,
    { for key, role in aws_iam_role.workload : key => role.arn },
  )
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
  for_each = contains(keys(local.managed_workload_roles), "donation") ? toset(["donation"]) : toset([])

  name   = "donation-runtime"
  role   = aws_iam_role.workload[each.key].id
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
  for_each = contains(keys(local.managed_workload_roles), "volunteer") ? toset(["volunteer"]) : toset([])

  name   = "volunteer-runtime"
  role   = aws_iam_role.workload[each.key].id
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
  for_each = (
    contains(keys(local.managed_workload_roles), "ngo") &&
    length(var.ngo_secret_arns) > 0
  ) ? toset(["ngo"]) : toset([])

  name   = "ngo-runtime"
  role   = aws_iam_role.workload[each.key].id
  policy = data.aws_iam_policy_document.ngo.json
}
