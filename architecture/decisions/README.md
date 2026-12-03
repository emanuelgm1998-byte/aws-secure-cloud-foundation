# Architecture decisions

| Decision | Rationale and trade-off |
| --- | --- |
| One regional root, three state keys | Prevent configuration drift and keep review consistent. Use separate accounts where account-level security services overlap. |
| Bootstrap state separate from managed state | Prevent a profile teardown from deleting its backing store. Bootstrap custody is a platform responsibility. |
| Split S3 audit and CloudWatch records | Config and CloudTrail archive centrally within the regional account. Flow records feed the CloudWatch filter. No cross-account aggregation is provisioned. |
| Default deny, optional egress | Start without routable workload security groups or NAT. Applications add their own targeted rules. |
| One saved binary reviewed and applied | Prevent changed inputs between plan and apply. Restrict reviewer access since the artifact contains input data. |
| Native test directory | Terraform only accepts a test directory within its root. The required top-level test catalog links to the executable tests. |
