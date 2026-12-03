# Configuration reference

Use one shared root at `terraform/environments`. The directories below it are profile input sets with distinct state keys. The provider is constrained to the supplied AWS account.

Generated inputs and outputs for [foundation](../terraform/environments/REFERENCE.md), [bootstrap](../terraform/bootstrap/REFERENCE.md), [networking](../terraform/modules/networking/REFERENCE.md), [identity](../terraform/modules/identity/REFERENCE.md), [encryption](../terraform/modules/encryption/REFERENCE.md), [logging](../terraform/modules/logging/REFERENCE.md), [security](../terraform/modules/security/REFERENCE.md), [monitoring](../terraform/modules/monitoring/REFERENCE.md) and [budgets](../terraform/modules/budgets/REFERENCE.md). Regenerate with terraform-docs 0.25.1 and `terraform-docs markdown table --output-file REFERENCE.md --output-mode replace COMPONENT_PATH`. CI uses `--output-check` to detect drift.

| Input | Default | Contract |
| --- | --- | --- |
| `account_id`, `profile`, `region`, `name` | Required | Account ID, known profile, commercial Region, lowercase deployment name. |
| `cidr`, `zones` | Required | IPv4 prefix /16–/25 and exactly two distinct standard AZ names in Region. Reordering AZs can replace subnets. |
| `nat`, `s3_endpoint` | `none`, false | NAT `none`, `single` or `per_az`. S3 gateway endpoint associates with app route tables. |
| `trail`, `flow`, `kms` | false | Multi-region management trail, regional CloudWatch VPC Flow Logs, and optional audit CMK for S3, CloudTrail, CloudWatch Logs and Config delivery. |
| `config`, `guardduty`, `security_hub` | false | Account/Region controls. CSPM requires Config. |
| `config_resource_types` | empty | Empty records supported regional types. Review coverage and cost if narrowing. |
| `service_role_boundary_arn` | null | Existing IAM permissions boundary for the Flow Logs and Config service roles. Enforce it on CI IAM writes. |
| `monitoring`, `reject_threshold` | false, 100 | Flow Logs required. Counts rejected records in five minutes. |
| `alarm_topic_arn` | null | Existing SNS topic for integration. Check topic and encryption policies. |
| `flow_retention_days`, `archive_retention_days` | 30, 365 | Valid CloudWatch interval and S3 retention for current and noncurrent versions. |
| `budget` | null | Monthly USD amount and one to ten recipient addresses. Account-wide alerts at 80% actual and 100% forecast. |
| `tags` | empty | Customer tags. Foundation ownership keys take precedence. |

**Starter:** [configuration](../terraform/environments/starter/foundation.tfvars.example) and [backend](../terraform/environments/starter/backend.hcl.example). Add a billing group address to enable alerts. Add log charge approval before enabling audit. Private apps need NAT or explicitly configured service endpoints for external dependencies.

**Professional:** [configuration](../terraform/environments/professional/foundation.tfvars.example) and [backend](../terraform/environments/professional/backend.hcl.example). Plan audit retention and access to the key. Monitoring is local unless integrated with SNS.

**Enterprise:** [configuration](../terraform/environments/enterprise/foundation.tfvars.example) and [backend](../terraform/environments/enterprise/backend.hcl.example). Check existing Config, GuardDuty and Security Hub ownership, then estimate coverage for the account's actual monitored resources. Optional `per_az` NAT removes a single-zone egress dependency. The example keeps NAT disabled.

Root outputs expose `network` (VPC, subnet IDs ordered by AZ input and application/data group IDs), `audit` (bucket, key and log group) and `governance` (security service, alarm and budget identifiers). Disabled resources return nulls. Bootstrap outputs `state_bucket` and `github_roles`.

Bootstrap accepts `region`, `account_id`, `bucket_name`, `github`, `existing_oidc_provider_arn` and optional `state_kms_key_arn`. Use the same state key ARN as backend `kms_key_id` when configured.
