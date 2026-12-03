# Foundation architecture

## Account and Region

Each profile owns a separate state object. The regional VPC contains two availability zones. IAM, the S3 state bucket and the GitHub trust relationship belong to the bootstrap layer, which has its own lifecycle. The optional multi-region trail collects management events from across the account into the audit bucket.

![Account and Region](diagrams/high-level.svg)

## Where a packet can go

Each subnet has a dedicated route table. Public subnets route to the Internet gateway, while public IPv4 assignment stays disabled. Application subnets can use an S3 gateway endpoint or a NAT gateway. A single NAT reduces hourly cost but makes both zones depend on its zone for Internet egress. A NAT per zone removes that dependency. Data subnets keep only the local VPC route. Workload teams must explicitly authorize application-to-database traffic in their security groups.

![Where a packet can go](diagrams/network.svg)

## Audit evidence and detection

CloudTrail archives management events and integrity digests in S3. AWS Config can write configuration history to a separate prefix. VPC Flow Logs go to CloudWatch Logs, where a metric filter counts rejected flow records and an alarm evaluates a five-minute window. GuardDuty and Security Hub CSPM add regional detection and posture findings. Before enabling them, establish whether a central security team already owns the account-level services.

![Audit evidence and detection](diagrams/security.svg)

## From pull request to approved change

Static checks run without AWS credentials. A manual run from the protected branch assumes the plan role through GitHub OIDC. The workflow encrypts the saved plan for two recipients and records its SHA-256 digest. After review, the protected deployment job obtains a separate session, decrypts the artifact, checks its digest and target, and applies the exact saved plan. Required reviewers and branch protection are GitHub settings the repository owner must configure before authorizing AWS access.

![From pull request to approved change](diagrams/deployment.svg)

## Terraform ownership and dependencies

The bootstrap root controls the state store and optional federation. The environment root composes networking, encryption, logging, security, monitoring and budgets. Logging consumes the VPC identifier and optional audit key. Config consumes the archive bucket, and the CloudWatch alarm consumes the flow log group. Starter, Professional and Enterprise select features through inputs to this same graph. Application workloads attach through the published subnet and security group outputs.

![Terraform ownership and dependencies](diagrams/components.svg)

