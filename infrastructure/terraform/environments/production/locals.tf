locals {
  normalized_project = lower(var.project_name)
  name_prefix        = "${local.normalized_project}-${var.environment}"
  cluster_name       = "${local.name_prefix}-eks"

  required_tags = {
    Project     = var.project_name
    Environment = var.environment
    CostCenter  = var.cost_center
    ManagedBy   = "Terraform"
    Owner       = var.owner
    Workload    = "SolidaryTech"
  }

  databases = {
    ngo = {
      database_name   = "ngodb"
      master_username = "ngo_admin"
    }
    donation = {
      database_name   = "donationdb"
      master_username = "donation_admin"
    }
  }

  enabled_databases = {
    for name, config in local.databases : name => config
    if var.enable_rds && (
      (name == "ngo" && var.enable_ngo_rds) ||
      (name == "donation" && var.enable_donation_rds)
    )
  }

  service_names = toset([
    "ngo-service",
    "donation-service",
    "volunteer-service",
  ])

  ecr_repository_names = toset([
    "solidarytech-ngo-service",
    "solidarytech-donation-service",
    "solidarytech-volunteer-service",
  ])
}
