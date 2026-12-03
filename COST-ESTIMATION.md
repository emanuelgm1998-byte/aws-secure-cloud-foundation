# Cost estimation

US East (N. Virginia), us-east-1, public on-demand USD rates reviewed December 3, 2026. One account and Region, 730 hours, low usage, excluding labor, credits, trials, free allowances, support and taxes. Confirm owner-specific rates and usage before deployment.

| Profile | Modeled monthly subtotal | Assumptions |
| --- | ---: | --- |
| Starter | $0.03 | 1 GB-month S3 state at $0.023, 1,000 S3 write-class requests at $0.005. Network without NAT or public IPv4. |
| Professional | $6.64 | Starter plus another GB-month and 1,000 writes for audit, one CMK ($1), 10,000 metered KMS requests ($0.03), 10 GB vended Flow Logs ingestion ($5), 5 GB-month compressed logs ($0.15), one metric and one standard alarm ($0.40). |
| Enterprise | $13.44 | Professional plus 200 Config continuous items ($0.60), 1,000 CSPM checks ($1), 0.05 million GuardDuty management events ($0.20) and 5 GB network/DNS telemetry ($5). |

These subtotals are rounded scenarios. They exclude variable transfer, query, archive recovery, additional CloudTrail copies, Security Hub finding ingestion and automation evaluation, and additional GuardDuty protection plans. GuardDuty telemetry is metered independently of customer-facing Flow Logs delivery. S3 volumes include state or log versions as specified in the model. Budgets informs owners and does not cap charges.

Starter models SSE-S3 state and no paid audit or NAT. An existing state CMK can be supplied for customers that need independent key policy and key lifecycle controls. Its recurring charges are excluded from the examples. See the [residual risks](docs/THREAT-MODEL.md).

- **NAT and IPv4.** Zonal NAT at $0.045/hour and one public IPv4 at $0.005/hour cost $36.50 per month per AZ, plus $0.045/GB and applicable transfer. Two AZs add $73 before usage. Centralizing NAT in one AZ can add cross-AZ transfer.
- **Endpoints.** S3 gateway endpoints carry no hourly or processing charge. Independently added interface endpoints commonly start at $0.01 per AZ-hour and $0.01/GB. Verify regional rates and data paths.
- **Encryption and storage.** Model KMS keys and metered requests, S3 versions and API requests, and CloudWatch ingestion and compressed retention. Price archival retrieval, queries and export separately.
- **Account posture.** Multiply Config items and CSPM checks by pricing tiers. Estimate GuardDuty by source and confirm account-level feature defaults.

Sources: [VPC](https://aws.amazon.com/vpc/pricing/), [PrivateLink](https://aws.amazon.com/privatelink/pricing/), [S3](https://aws.amazon.com/s3/pricing/), [KMS](https://aws.amazon.com/kms/pricing/), [CloudWatch](https://aws.amazon.com/cloudwatch/pricing/), [Config](https://aws.amazon.com/config/pricing/), [GuardDuty](https://aws.amazon.com/guardduty/pricing/), [Security Hub CSPM](https://aws.amazon.com/security-hub/cspm/pricing/) and [Budgets](https://aws.amazon.com/aws-cost-management/aws-budgets/pricing/).
