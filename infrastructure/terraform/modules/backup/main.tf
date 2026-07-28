data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

check "velero_irsa_inputs" {
  assert {
    condition = (
      !var.enable_velero_irsa ||
      (var.oidc_provider_arn != null && var.oidc_provider_url != null)
    )
    error_message = "OIDC provider ARN e URL são obrigatórios quando o IRSA do Velero está habilitado."
  }
}

locals {
  bucket_name        = lower("${var.bucket_name_prefix}-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.name}")
  oidc_hostpath      = var.enable_velero_irsa ? replace(var.oidc_provider_url, "https://", "") : null
  create_velero_role = var.enable_velero_irsa && var.existing_velero_role_arn == null
  velero_role_arn = (
    !var.enable_velero_irsa
    ? null
    : var.existing_velero_role_arn != null
    ? var.existing_velero_role_arn
    : aws_iam_role.velero[0].arn
  )
}

resource "aws_s3_bucket" "velero" {
  bucket        = local.bucket_name
  force_destroy = var.force_destroy

  tags = {
    Name    = local.bucket_name
    Service = "velero"
  }
}

resource "aws_s3_bucket_ownership_controls" "velero" {
  bucket = aws_s3_bucket.velero.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "velero" {
  bucket = aws_s3_bucket.velero.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "velero" {
  bucket = aws_s3_bucket.velero.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "velero" {
  bucket = aws_s3_bucket.velero.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "velero" {
  bucket = aws_s3_bucket.velero.id

  rule {
    id     = "backup-retention"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }
  }

  depends_on = [aws_s3_bucket_versioning.velero]
}

data "aws_iam_policy_document" "bucket" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.velero.arn,
      "${aws_s3_bucket.velero.arn}/*",
    ]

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

resource "aws_s3_bucket_policy" "velero" {
  bucket = aws_s3_bucket.velero.id
  policy = data.aws_iam_policy_document.bucket.json
}

data "aws_iam_policy_document" "velero_assume_role" {
  count = var.enable_velero_irsa ? 1 : 0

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
      values   = ["system:serviceaccount:${var.kubernetes_namespace}:${var.service_account_name}"]
    }
  }
}

resource "aws_iam_role" "velero" {
  count = local.create_velero_role ? 1 : 0

  name               = "${var.role_name_prefix}-velero"
  assume_role_policy = data.aws_iam_policy_document.velero_assume_role[0].json

  tags = {
    Service = "velero"
  }
}

data "aws_iam_policy_document" "velero" {
  statement {
    sid    = "ListBackupBucket"
    effect = "Allow"
    actions = [
      "s3:GetBucketLocation",
      "s3:ListBucket",
    ]
    resources = [aws_s3_bucket.velero.arn]
  }

  statement {
    sid    = "ManageBackupObjects"
    effect = "Allow"
    actions = [
      "s3:AbortMultipartUpload",
      "s3:DeleteObject",
      "s3:GetObject",
      "s3:ListMultipartUploadParts",
      "s3:PutObject",
    ]
    resources = ["${aws_s3_bucket.velero.arn}/*"]
  }

  statement {
    sid    = "DiscoverVolumesAndSnapshots"
    effect = "Allow"
    actions = [
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeSnapshots",
      "ec2:DescribeTags",
      "ec2:DescribeVolumes",
      "ec2:DescribeVolumeAttribute",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "ManageVeleroSnapshots"
    effect = "Allow"
    actions = [
      "ec2:CreateSnapshot",
      "ec2:CreateTags",
      "ec2:CreateVolume",
      "ec2:DeleteSnapshot",
    ]
    resources = [
      "arn:${data.aws_partition.current.partition}:ec2:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:snapshot/*",
      "arn:${data.aws_partition.current.partition}:ec2:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:volume/*",
    ]
  }
}

resource "aws_iam_role_policy" "velero" {
  count = local.create_velero_role ? 1 : 0

  name   = "velero-backup"
  role   = aws_iam_role.velero[0].id
  policy = data.aws_iam_policy_document.velero.json
}
