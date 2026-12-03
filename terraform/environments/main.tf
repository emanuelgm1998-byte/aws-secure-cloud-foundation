terraform {
  required_version = ">= 1.10.0, < 2.0.0"
  backend "s3" {
    encrypt      = true
    use_lockfile = true
  }
  required_providers {
    aws = { source = "hashicorp/aws", version = "6.28.0" }
  }
}
variable "foundation" {
  description = "Account, topology and explicit feature selections for this state."
  type = object({
    account_id                = string
    profile                   = string
    region                    = string
    name                      = string
    cidr                      = string
    zones                     = list(string)
    nat                       = optional(string, "none")
    s3_endpoint               = optional(bool, false)
    trail                     = optional(bool, false)
    flow                      = optional(bool, false)
    kms                       = optional(bool, false)
    guardduty                 = optional(bool, false)
    config                    = optional(bool, false)
    security_hub              = optional(bool, false)
    monitoring                = optional(bool, false)
    flow_retention_days       = optional(number, 30)
    archive_retention_days    = optional(number, 365)
    reject_threshold          = optional(number, 100)
    alarm_topic_arn           = optional(string)
    budget                    = optional(object({ amount_usd = number, emails = set(string) }))
    config_resource_types     = optional(set(string), [])
    service_role_boundary_arn = optional(string)
    tags                      = optional(map(string), {})
  })
  validation {
    condition     = can(regex("^[0-9]{12}$", var.foundation.account_id)) && contains(["starter", "professional", "enterprise"], var.foundation.profile) && can(regex("^[a-z][a-z0-9-]{1,19}[a-z0-9]$", var.foundation.name))
    error_message = "Supply a 12-digit account ID, known profile and 3–21 character lowercase name."
  }
  validation {
    condition     = (!var.foundation.monitoring || var.foundation.flow) && (!var.foundation.kms || var.foundation.trail || var.foundation.flow || var.foundation.config) && (!var.foundation.security_hub || var.foundation.config)
    error_message = "Monitoring needs Flow Logs, Audit KMS needs CloudTrail, Flow Logs or Config, and Security Hub CSPM needs AWS Config."
  }
  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.foundation.flow_retention_days) && var.foundation.archive_retention_days >= 30 && floor(var.foundation.archive_retention_days) == var.foundation.archive_retention_days && var.foundation.reject_threshold > 0
    error_message = "Use a supported CloudWatch retention period, at least 30 integer archive days and a positive alarm threshold."
  }
}
provider "aws" {
  region              = var.foundation.region
  allowed_account_ids = [var.foundation.account_id]
  default_tags {
    tags = merge(var.foundation.tags, {
      Project     = "aws-secure-cloud-foundation"
      ManagedBy   = "Terraform"
      Environment = var.foundation.profile
    })
  }
}
data "aws_partition" "current" {}
locals {
  cfg          = var.foundation
  partition    = data.aws_partition.current.partition
  name         = "${local.cfg.name}-${local.cfg.profile}"
  trail_arn    = "arn:${local.partition}:cloudtrail:${local.cfg.region}:${local.cfg.account_id}:trail/${local.name}-trail"
  flow_log_arn = "arn:${local.partition}:logs:${local.cfg.region}:${local.cfg.account_id}:log-group:/foundation/${local.name}/flow"
}
module "networking" {
  source      = "../modules/networking"
  name        = local.name
  region      = local.cfg.region
  cidr        = local.cfg.cidr
  zones       = local.cfg.zones
  nat         = local.cfg.nat
  s3_endpoint = local.cfg.s3_endpoint
}
module "encryption" {
  source        = "../modules/encryption"
  name          = local.name
  enabled       = local.cfg.kms
  account       = local.cfg.account_id
  partition     = local.partition
  dns_suffix    = data.aws_partition.current.dns_suffix
  region        = local.cfg.region
  enable_trail  = local.cfg.trail
  enable_flow   = local.cfg.flow
  enable_config = local.cfg.config
  trail_arn     = local.trail_arn
  flow_log_arn  = local.flow_log_arn
}
module "logging" {
  source                    = "../modules/logging"
  name                      = local.name
  bucket_name               = "${local.name}-${local.cfg.account_id}-audit"
  account                   = local.cfg.account_id
  partition                 = local.partition
  region                    = local.cfg.region
  vpc_id                    = module.networking.vpc_id
  trail_arn                 = local.trail_arn
  flow_log_arn              = local.flow_log_arn
  kms_arn                   = module.encryption.key_arn
  enable_trail              = local.cfg.trail
  enable_config             = local.cfg.config
  enable_flow               = local.cfg.flow
  retention                 = local.cfg.flow_retention_days
  archive_days              = local.cfg.archive_retention_days
  service_role_boundary_arn = local.cfg.service_role_boundary_arn
}
module "security" {
  source                    = "../modules/security"
  name                      = local.name
  partition                 = local.partition
  account                   = local.cfg.account_id
  guardduty                 = local.cfg.guardduty
  security_hub              = local.cfg.security_hub
  config                    = local.cfg.config
  archive_bucket            = module.logging.archive_bucket
  config_resource_types     = local.cfg.config_resource_types
  kms_arn                   = module.encryption.key_arn
  service_role_boundary_arn = local.cfg.service_role_boundary_arn
}
module "monitoring" {
  source           = "../modules/monitoring"
  name             = local.name
  enabled          = local.cfg.monitoring
  flow_group       = module.logging.flow_group
  alarm_topic_arn  = local.cfg.alarm_topic_arn
  reject_threshold = local.cfg.reject_threshold
}
module "budgets" {
  source = "../modules/budgets"
  name   = local.name
  budget = local.cfg.budget
}
output "network" {
  description = "VPC, subnet IDs in input AZ order and default-deny workload security groups."
  value = {
    vpc_id          = module.networking.vpc_id
    subnets         = module.networking.subnets
    security_groups = module.networking.security_groups
  }
}
output "audit" {
  description = "Audit bucket, customer-managed key and CloudWatch group when enabled."
  value = {
    bucket     = module.logging.archive_bucket
    kms_arn    = module.encryption.key_arn
    flow_group = module.logging.flow_group
  }
}
output "governance" {
  description = "Enabled detective controls, alarm and budget identifiers."
  value = {
    guardduty    = module.security.guardduty_id
    security_hub = module.security.security_hub_arn
    config       = module.security.config_recorder
    alarm        = module.monitoring.alarm_name
    budget       = module.budgets.budget_name
  }
}
