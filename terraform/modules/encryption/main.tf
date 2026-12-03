variable "name" { type = string }
variable "enabled" { type = bool }
variable "account" { type = string }
variable "partition" { type = string }
variable "dns_suffix" { type = string }
variable "trail_arn" { type = string }
variable "flow_log_arn" { type = string }
variable "region" { type = string }
variable "enable_trail" { type = bool }
variable "enable_flow" { type = bool }
variable "enable_config" { type = bool }
resource "aws_kms_key" "logs" {
  count                   = var.enabled ? 1 : 0
  description             = "${var.name} audit encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([{
      Sid       = "EnableAccountIAM"
      Effect    = "Allow"
      Principal = { AWS = "arn:${var.partition}:iam::${var.account}:root" }
      Action    = "kms:*"
      Resource  = "*"
      }], [for statement in [{
        Sid       = "TrailDataKeys"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = ["kms:GenerateDataKey*"]
        Resource  = "*"
        Condition = {
          StringEquals = { "aws:SourceArn" = var.trail_arn }
          StringLike   = { "kms:EncryptionContext:aws:cloudtrail:arn" = "arn:${var.partition}:cloudtrail:*:${var.account}:trail/*" }
        }
        }, {
        Sid       = "TrailDescribeKey"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = ["kms:DescribeKey"]
        Resource  = "*"
        }] : statement if var.enable_trail], [for statement in [{
        Sid       = "RegionalCloudWatchLogs"
        Effect    = "Allow"
        Principal = { Service = "logs.${var.region}.${var.dns_suffix}" }
        Action    = ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:DescribeKey"]
        Resource  = "*"
        Condition = { ArnEquals = { "kms:EncryptionContext:aws:logs:arn" = var.flow_log_arn } }
        }] : statement if var.enable_flow], [for statement in [{
        Sid       = "ConfigDelivery"
        Effect    = "Allow"
        Principal = { Service = "config.amazonaws.com" }
        Action    = ["kms:Decrypt", "kms:GenerateDataKey"]
        Resource  = "*"
        Condition = {
          StringEquals = { "AWS:SourceAccount" = var.account }
          ArnLike      = { "AWS:SourceArn" = "arn:${var.partition}:config:${var.region}:${var.account}:*" }
        }
    }] : statement if var.enable_config])
  })
}
resource "aws_kms_alias" "logs" {
  count         = var.enabled ? 1 : 0
  name          = "alias/${var.name}-audit"
  target_key_id = aws_kms_key.logs[0].key_id
}
output "key_arn" { value = one(aws_kms_key.logs[*].arn) }
