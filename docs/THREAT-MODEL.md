# Threat model

Protect the AWS account, Terraform state, saved plans, audit data and operator identities. Trust boundaries are GitHub to AWS STS, operators to AWS APIs, service principals to logging destinations, and application/data subnet attachments. See the [threat register](../architecture/threat-model/register.md) for mitigations and responsibilities.

Treat AWS Organizations policy, GitHub environment settings, key escrow and backup, and any destination outside the account as customer-managed controls. Verify policy and delivery behavior in a designated account in a future authorized engagement.

Starter uses SSE-S3 for state unless the owner supplies an existing CMK, and leaves paid audit off unless explicitly enabled. This avoids a recurring key and log charge for light accounts. SSE-S3 provides at-rest protection while giving customers less control over key separation than SSE-KMS. Standalone, versioned S3 buckets retain data in their configured Region. Separate-region recovery and independent log custody are residual risks to resolve where required. See the [cost model](../COST-ESTIMATION.md).

The plan artifact uses AES-256-GCM with independent RSA-OAEP recipient keys for review and deployment. The deploy key is protected by the GitHub deployment environment. A maintainer with protected-branch or environment administration privileges can still subvert the approval model. Protect workflow changes, restrict recipient changes, and rotate keys following personnel and access changes.
