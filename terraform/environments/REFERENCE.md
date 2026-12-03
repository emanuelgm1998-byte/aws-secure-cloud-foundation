<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10.0, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | 6.28.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.28.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_budgets"></a> [budgets](#module\_budgets) | ../modules/budgets | n/a |
| <a name="module_encryption"></a> [encryption](#module\_encryption) | ../modules/encryption | n/a |
| <a name="module_logging"></a> [logging](#module\_logging) | ../modules/logging | n/a |
| <a name="module_monitoring"></a> [monitoring](#module\_monitoring) | ../modules/monitoring | n/a |
| <a name="module_networking"></a> [networking](#module\_networking) | ../modules/networking | n/a |
| <a name="module_security"></a> [security](#module\_security) | ../modules/security | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/6.28.0/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_foundation"></a> [foundation](#input\_foundation) | Account, topology and explicit feature selections for this state. | <pre>object({<br/>    account_id                = string<br/>    profile                   = string<br/>    region                    = string<br/>    name                      = string<br/>    cidr                      = string<br/>    zones                     = list(string)<br/>    nat                       = optional(string, "none")<br/>    s3_endpoint               = optional(bool, false)<br/>    trail                     = optional(bool, false)<br/>    flow                      = optional(bool, false)<br/>    kms                       = optional(bool, false)<br/>    guardduty                 = optional(bool, false)<br/>    config                    = optional(bool, false)<br/>    security_hub              = optional(bool, false)<br/>    monitoring                = optional(bool, false)<br/>    flow_retention_days       = optional(number, 30)<br/>    archive_retention_days    = optional(number, 365)<br/>    reject_threshold          = optional(number, 100)<br/>    alarm_topic_arn           = optional(string)<br/>    budget                    = optional(object({ amount_usd = number, emails = set(string) }))<br/>    config_resource_types     = optional(set(string), [])<br/>    service_role_boundary_arn = optional(string)<br/>    tags                      = optional(map(string), {})<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_audit"></a> [audit](#output\_audit) | Audit bucket, customer-managed key and CloudWatch group when enabled. |
| <a name="output_governance"></a> [governance](#output\_governance) | Enabled detective controls, alarm and budget identifiers. |
| <a name="output_network"></a> [network](#output\_network) | VPC, subnet IDs in input AZ order and default-deny workload security groups. |
<!-- END_TF_DOCS -->