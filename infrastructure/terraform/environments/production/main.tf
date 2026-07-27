check "eks_endpoint_access" {
  assert {
    condition     = !var.enable_eks || var.cluster_endpoint_private_access || var.cluster_endpoint_public_access
    error_message = "Ao menos um endpoint privado ou público deve estar habilitado para o EKS."
  }
}

check "eks_public_endpoint_admin_cidrs" {
  assert {
    condition = (
      !var.enable_eks ||
      !var.cluster_endpoint_public_access ||
      length(var.admin_cidrs) > 0
    )
    error_message = "O endpoint público do EKS exige pelo menos um CIDR administrativo /32."
  }
}

check "backup_requires_eks" {
  assert {
    condition     = !var.enable_backup || var.enable_eks
    error_message = "Backup com IRSA requer enable_eks = true."
  }
}

check "production_requires_dedicated_roles" {
  assert {
    condition = (
      var.existing_eks_cluster_role_arn == null &&
      var.existing_eks_node_role_arn == null &&
      length(var.existing_workload_role_arns) == 0 &&
      var.existing_velero_role_arn == null
    )
    error_message = "Production exige roles dedicadas; reutilização acadêmica é exclusiva de development."
  }
}

module "networking" {
  source = "../../modules/networking"

  name_prefix          = local.name_prefix
  cluster_name         = local.cluster_name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
  nat_gateway_per_az   = var.nat_gateway_per_az
}

module "ecr" {
  count  = var.manage_ecr_repositories ? 1 : 0
  source = "../../modules/ecr"

  repository_names = local.ecr_repository_names
  images_to_keep   = var.ecr_images_to_keep
}

data "aws_ecr_repository" "shared" {
  for_each = var.manage_ecr_repositories ? toset([]) : local.ecr_repository_names

  name = each.value
}

module "sqs" {
  source = "../../modules/sqs"

  name_prefix                = local.name_prefix
  message_retention_seconds  = var.sqs_message_retention_seconds
  visibility_timeout_seconds = var.sqs_visibility_timeout_seconds
  max_receive_count          = var.sqs_max_receive_count
}

module "dynamodb" {
  source = "../../modules/dynamodb"

  table_name                     = "${local.name_prefix}-volunteers"
  point_in_time_recovery_enabled = var.dynamodb_point_in_time_recovery_enabled
  deletion_protection_enabled    = var.enable_deletion_protection
}

module "observability" {
  count  = var.enable_observability ? 1 : 0
  source = "../../modules/observability"

  name_prefix    = var.environment
  service_names  = local.service_names
  retention_days = var.cloudwatch_log_retention_days
}

module "eks" {
  count  = var.enable_eks ? 1 : 0
  source = "../../modules/eks"

  cluster_name       = local.cluster_name
  aws_region         = var.aws_region
  kubernetes_version = var.kubernetes_version
  environment        = var.environment

  vpc_id             = module.networking.vpc_id
  private_subnet_ids = module.networking.private_subnet_ids

  endpoint_private_access = var.cluster_endpoint_private_access
  endpoint_public_access  = var.cluster_endpoint_public_access
  public_access_cidrs     = var.admin_cidrs
  cluster_role_arn        = var.existing_eks_cluster_role_arn
  node_role_arn           = var.existing_eks_node_role_arn

  enable_control_plane_logs    = var.enable_control_plane_logs
  cluster_log_types            = var.cluster_log_types
  log_retention_days           = var.cloudwatch_log_retention_days
  cluster_admin_principal_arns = var.cluster_admin_principal_arns

  node_capacity_type  = var.use_spot ? "SPOT" : "ON_DEMAND"
  node_instance_types = var.node_instance_types
  node_ami_type       = var.node_ami_type
  node_min_size       = var.node_min_size
  node_desired_size   = var.node_desired_size
  node_max_size       = var.node_max_size
  node_disk_size      = var.node_disk_size
}

module "rds" {
  count  = length(local.enabled_databases) > 0 ? 1 : 0
  source = "../../modules/rds"

  name_prefix = local.name_prefix
  vpc_id      = module.networking.vpc_id
  subnet_ids  = module.networking.private_subnet_ids
  allowed_security_group_ids = var.enable_eks ? {
    eks_workloads = module.eks[0].workload_security_group_id
  } : {}

  databases                    = local.enabled_databases
  engine_version               = var.postgres_engine_version
  instance_class               = var.rds_instance_class
  allocated_storage            = var.rds_allocated_storage
  max_allocated_storage        = var.rds_max_allocated_storage
  multi_az                     = var.rds_multi_az
  backup_retention_period      = var.rds_backup_retention_days
  deletion_protection          = var.enable_deletion_protection
  skip_final_snapshot          = var.rds_skip_final_snapshot
  performance_insights_enabled = var.rds_performance_insights_enabled
}

module "iam" {
  count  = var.enable_eks ? 1 : 0
  source = "../../modules/iam"

  name_prefix        = "${local.name_prefix}-workload"
  oidc_provider_arn  = module.eks[0].oidc_provider_arn
  oidc_provider_url  = module.eks[0].oidc_provider_url
  existing_role_arns = var.existing_workload_role_arns

  sqs_queue_arn      = module.sqs.queue_arn
  dynamodb_table_arn = module.dynamodb.table_arn
  donation_secret_arns = contains(keys(local.enabled_databases), "donation") ? toset([
    module.rds[0].secret_arns["donation"],
  ]) : toset([])
  ngo_secret_arns = contains(keys(local.enabled_databases), "ngo") ? toset([
    module.rds[0].secret_arns["ngo"],
  ]) : toset([])
}

module "backup" {
  count  = var.enable_backup && var.enable_eks ? 1 : 0
  source = "../../modules/backup"

  bucket_name_prefix       = "${local.name_prefix}-velero"
  role_name_prefix         = local.name_prefix
  oidc_provider_arn        = module.eks[0].oidc_provider_arn
  oidc_provider_url        = module.eks[0].oidc_provider_url
  existing_velero_role_arn = var.existing_velero_role_arn

  noncurrent_version_expiration_days = var.backup_noncurrent_expiration_days
}
