# Customer-managed GitHub role permissions

Bootstrap provisions the two trust relationships and binds the exact S3 state key and lock permissions. The plan role can read state and maintain its lock. The deployment role can read/write state and maintain its lock. With a customer-provided state CMK, its grants constrain KMS to S3 in the state Region and the exact object ARNs.

Provide approved customer-managed policy ARNs for resource API permissions. Only permission sets for the selected profile and approved controls should be supplied. At minimum, review the following action families and catalogue supported resource and condition keys for the actual account and region.

| Resource family | Plan role | Deployment role |
| --- | --- | --- |
| VPC, subnet, routes, security groups, addresses, endpoints, flow logs | EC2 Describe calls for the managed resource types | Include plan reads and approved EC2 create, modify, tagging and association actions for the configured features. Scope request and resource tags where supported. |
| S3 audit | Read bucket metadata, policy, access controls, encryption, versioning and lifecycle for the exact audit bucket | Include corresponding bucket configuration writes for that ARN. Reserve object reads and purge for separate operator roles. |
| IAM service roles | Get roles, inline policies and attachments by exact name | Create the named flow and Config roles only with an approved boundary. Allow attachment of the named Config AWS-managed policy only. Scope `iam:PassRole` to each role and the matching service using `iam:PassedToService`. |
| KMS and CloudWatch | Read key, alias, log group, filter and alarm metadata | Limit key and alias administration to the audit key and alias. Limit updates to the named log group and alarm. Keep KMS deletion with a break-glass principal. |
| CloudTrail, Config, GuardDuty, Security Hub and Budgets | Read selected regional/account service settings | Add mutations only for enabled features. Permit service-linked-role creation only where required and condition it on `iam:AWSServiceName`. Review first-enable behavior in the account. |

Some AWS Describe, list and create operations require a wildcard resource. Limit those statements by action, region or service-specific conditions where supported. Do not grant broad IAM writes, root policy editing, state object deletion, or permission to change the OIDC trust roles from the foundation pipeline. Set `service_role_boundary_arn` when creating the Flow Logs or Config role through CI. Enforce the same boundary in the deployment role policy. The final customer policies, boundary and integration test remain onboarding work.

[Service authorization reference](https://docs.aws.amazon.com/service-authorization/latest/reference/reference_policies_actions-resources-contextkeys.html)
