# Threat register

| Scenario | Implemented safeguard | Residual risk and owner |
| --- | --- | --- |
| Compromised pull request seeks AWS access | Offline checks have no OIDC. AWS jobs require protected main and private repo. Trust binds repo and environment. | GitHub admin can change reviewers or branch rules. Repository owner enforces controls and monitors changes. |
| State disclosure or concurrent mutation | S3 TLS, SSE-S3, versioning, native lock and narrowly scoped object grants. | Authorized readers see sensitive values; administrators can bypass or alter policy. Platform owner reviews access and backups. |
| Lateral movement or data Internet exposure | Two private tiers, default-deny groups, dedicated route tables and no default data route. | Workload teams can weaken groups or routes if permitted. Enforce organization-level guardrails where appropriate. |
| Audit suppression | Signed CloudTrail digests, KMS option, versioned archive and scoped delivery policies. | Audit bucket and its key remain in the same account, and authorized admins may alter or delete them. Add independent archival for higher assurance. |
| Credential or plan leakage | Short-lived sessions, ignored input files and 24-hour plan retention. | Plan archive can contain raw configuration. Limit access and classify artifacts. |
| Misconfiguration evades detective controls | Config, GuardDuty and CSPM can be enabled together. | Disabled controls or limited recorder scope can create gaps. Security owner reviews all account and Region coverage. |
