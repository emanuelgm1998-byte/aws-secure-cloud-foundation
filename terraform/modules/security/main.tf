variable "name" { type = string }
variable "partition" { type = string }
variable "account" { type = string }
variable "guardduty" { type = bool }
variable "security_hub" { type = bool }
variable "config" { type = bool }
variable "archive_bucket" { type = string }
variable "config_resource_types" { type = set(string) }
variable "kms_arn" { type = string }
variable "service_role_boundary_arn" { type = string }
resource "aws_guardduty_detector" "this" {
  count                        = var.guardduty ? 1 : 0
  enable                       = true
  finding_publishing_frequency = "FIFTEEN_MINUTES"
}
resource "aws_securityhub_account" "this" {
  count                     = var.security_hub ? 1 : 0
  enable_default_standards  = true
  control_finding_generator = "SECURITY_CONTROL"
}
resource "aws_iam_role" "config" {
  count                = var.config ? 1 : 0
  name                 = "${var.name}-config"
  permissions_boundary = var.service_role_boundary_arn
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "config.amazonaws.com" }
      Condition = { StringEquals = { "aws:SourceAccount" = var.account } }
    }]
  })
}
resource "aws_iam_role_policy_attachment" "config" {
  count      = var.config ? 1 : 0
  role       = aws_iam_role.config[0].name
  policy_arn = "arn:${var.partition}:iam::aws:policy/service-role/AWS_ConfigRole"
}
resource "aws_config_configuration_recorder" "this" {
  count    = var.config ? 1 : 0
  name     = var.name
  role_arn = aws_iam_role.config[0].arn
  recording_group {
    all_supported                 = length(var.config_resource_types) == 0
    include_global_resource_types = false
    resource_types                = length(var.config_resource_types) == 0 ? null : var.config_resource_types
  }
  depends_on = [aws_iam_role_policy_attachment.config]
}
resource "aws_config_delivery_channel" "this" {
  count          = var.config ? 1 : 0
  name           = var.name
  s3_bucket_name = var.archive_bucket
  s3_key_prefix  = "config"
  s3_kms_key_arn = var.kms_arn
  depends_on     = [aws_config_configuration_recorder.this]
}
resource "aws_config_configuration_recorder_status" "this" {
  count      = var.config ? 1 : 0
  name       = aws_config_configuration_recorder.this[0].name
  is_enabled = true
  depends_on = [aws_config_delivery_channel.this]
}
output "guardduty_id" { value = one(aws_guardduty_detector.this[*].id) }
output "security_hub_arn" { value = one(aws_securityhub_account.this[*].arn) }
output "config_recorder" { value = one(aws_config_configuration_recorder.this[*].name) }
