<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10.0, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.28.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 6.28.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_config_configuration_recorder.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/config_configuration_recorder) | resource |
| [aws_config_configuration_recorder_status.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/config_configuration_recorder_status) | resource |
| [aws_config_delivery_channel.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/config_delivery_channel) | resource |
| [aws_guardduty_detector.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/guardduty_detector) | resource |
| [aws_iam_role.config](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.config](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_securityhub_account.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/securityhub_account) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_account"></a> [account](#input\_account) | n/a | `string` | n/a | yes |
| <a name="input_archive_bucket"></a> [archive\_bucket](#input\_archive\_bucket) | n/a | `string` | n/a | yes |
| <a name="input_config"></a> [config](#input\_config) | n/a | `bool` | n/a | yes |
| <a name="input_config_resource_types"></a> [config\_resource\_types](#input\_config\_resource\_types) | n/a | `set(string)` | n/a | yes |
| <a name="input_guardduty"></a> [guardduty](#input\_guardduty) | n/a | `bool` | n/a | yes |
| <a name="input_kms_arn"></a> [kms\_arn](#input\_kms\_arn) | n/a | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | n/a | `string` | n/a | yes |
| <a name="input_partition"></a> [partition](#input\_partition) | n/a | `string` | n/a | yes |
| <a name="input_security_hub"></a> [security\_hub](#input\_security\_hub) | n/a | `bool` | n/a | yes |
| <a name="input_service_role_boundary_arn"></a> [service\_role\_boundary\_arn](#input\_service\_role\_boundary\_arn) | n/a | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_config_recorder"></a> [config\_recorder](#output\_config\_recorder) | n/a |
| <a name="output_guardduty_id"></a> [guardduty\_id](#output\_guardduty\_id) | n/a |
| <a name="output_security_hub_arn"></a> [security\_hub\_arn](#output\_security\_hub\_arn) | n/a |
<!-- END_TF_DOCS -->