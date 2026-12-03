![AWS Secure Cloud Foundation](assets/banner.png)

# AWS Secure Cloud Foundation

Version 1.0.0 · Enterprise cloud infrastructure · [Español](README.es.md)

A reusable Terraform foundation for teams that need a segmented AWS network, policy-scoped delivery identities, and an audit baseline with explicit cost controls. A common Terraform root gives teams a predictable approval and deployment workflow across profiles.

## Business use

Startups and SaaS teams often build networking, access and audit controls separately for each new account. This creates configuration drift, delays onboarding and makes the cost of security coverage difficult to estimate. The foundation provides a repeatable baseline so platform owners can review one design, select controls for each environment and keep application delivery independent.

## Architecture

Every profile has its own S3 state key. The bootstrap root owns the state bucket and optional OIDC roles. The environment root owns the VPC and regional controls. This separation lets operators retire a workload environment while preserving the state store and its recovery history.

![Regional foundation architecture](architecture/diagrams/high-level.svg)

Trace application egress, audit delivery and the approved-plan handoff through the five diagrams in the [architecture guide](architecture/ARCHITECTURE.md).

## Capabilities

- Two-AZ IPv4 VPC with public, private application and isolated data tiers. Includes six route tables, default-deny attachment groups and optional single-AZ or per-AZ NAT.
- Optional S3 gateway endpoint, validated CloudTrail management logs, CloudWatch Flow Logs, customer-managed KMS encryption, Config, GuardDuty and Security Hub CSPM.
- Versioned TLS-only S3 remote state with native locking, and separate GitHub OIDC roles scoped to the profile and repository.
- Offline Terraform mock tests, static scanners, manual GitHub dispatch and reviewed saved-plan deployment.

The stack uses Terraform 1.17.1 for automated validation, AWS provider 6.28.0 and GitHub Actions. Bash and PowerShell entry points support authorized operators on Linux and Windows.

## Profiles

| Profile | Sample selections | Intended use |
| --- | --- | --- |
| Starter | Network baseline. Budget and audit opt-in. | Early platform or low-volume account. |
| Professional | CloudTrail, KMS, Flow Logs, CloudWatch alarm and S3 gateway endpoint. | SaaS and production platform accounts requiring audit and monitoring. |
| Enterprise | Professional features, plus GuardDuty, Config and Security Hub CSPM. | Accounts requiring continuous posture and threat visibility. |

Each profile has separate inputs and state. All sample profiles leave NAT off. Optional workload entry points cover ALB, EC2, ECS Fargate, RDS, CloudFront and WAF. [Workload integration guide](examples/README.md)

## Quick start

1. Run `bash scripts/validate.sh` or `pwsh -File scripts/validate.ps1` from the repository root. Terraform provider initialization requires public registry access.
2. Select a profile and copy its configuration and backend samples. Set the account, region, zones, CIDR, retention and any cost opt-ins.
3. An authorized AWS administrator prepares state and configures the local identity or GitHub OIDC roles. [Deployment guide](docs/DEPLOYMENT.md)
4. Run the profile's deploy entry point in a future authorized session. Review its plan before approving any change.

[Configuration and outputs](docs/CONFIGURATION.md) · [Cost model](COST-ESTIMATION.md) · [Architecture decisions](architecture/decisions/README.md)

## Security and assurance

Application and data subnets receive no automatic public IPs. Data route tables receive no default Internet or NAT route. S3 uses server-side encryption and supports customer-managed keys. The audit CMK also covers CloudTrail, CloudWatch Logs and Config delivery when enabled. Role trust matches exact GitHub environment subjects, and saved plan artifacts are encrypted for separate reviewer and deployment recipients.

Follow the [threat model](docs/THREAT-MODEL.md) and [operations guide](docs/OPERATIONS.md) when preparing the account. The design maps to all six [AWS Well-Architected pillars](docs/WELL-ARCHITECTED.md). Review the [validation report](VALIDATION.md) for executed checks and release blockers.

The last recorded run passed five Terraform mock tests and five plan-guard unit tests. Checkov reported 14 failed checks and zero skips. Live AWS integration and hosted deployment approval await an authorized test. [Findings by rule](docs/SCAN-FINDINGS.md)

The baseline is scoped to a single commercial AWS account and Region per state. Account-level security services may already be managed centrally. Profile co-location requires ownership review. Workloads, multi-account aggregation, private endpoint policies tailored to applications and end-to-end AWS integration testing remain implementation work.

## Commercial use

The product supports a future reusable template or implementation engagement. Publication and redistribution depend on a licensing decision by the owner. [Commercial brief](docs/COMMERCIAL.md) · [License status](LICENSE)


## Author and credentials

**Emanuel Gonzalez Michea** · [LinkedIn](https://www.linkedin.com/in/emanuel-gonzalez-michea/) · [GitHub](https://github.com/emanuelgm1998-byte)

Select a badge to verify the credential on Credly.

<a href="https://www.credly.com/badges/c7b45e88-75bf-41cf-9637-da95e00c4543"><img src="assets/aws-developer.png" width="126" height="126" alt="AWS Certified Developer – Associate" title="AWS Certified Developer – Associate"></a>
<a href="https://www.credly.com/badges/896d0fff-96f8-4eb8-8428-bc3d9430b7ce"><img src="assets/security-plus.png" width="126" height="126" alt="CompTIA Security+ ce Certification" title="CompTIA Security+ ce Certification"></a>
