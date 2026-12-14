![AWS Secure Cloud Foundation](assets/banner.png)

# AWS Secure Cloud Foundation

**Review network, access and audit changes before the first workload goes live.**

Engineering candidate 1.0.0 · AWS Architecture Series 01/07 · [Español](README.es.md)

A reusable Terraform foundation for teams that need a segmented AWS network, policy-scoped delivery identities, and an audit baseline with explicit cost controls. A common Terraform root gives teams a predictable approval and deployment workflow across profiles.

**Delivery status:** implemented Terraform and local validation. Checkov has 14 unresolved findings; live AWS deployment remains untested. [Validation and acceptance](VALIDATION.md)

[Architecture](#architecture) · [Quick start](#quick-start) · [Validation](#security-and-assurance) · [Commercial enquiries](#delivery-and-commercial-enquiries)

## Business value

For platform leads, SaaS engineering teams and cloud consultants establishing a repeatable AWS account baseline. The foundation gives networking, identity and audit controls one reviewable configuration before application teams add workloads.

| Team need | Delivered mechanism | Practical value |
| --- | --- | --- |
| Repeat environment setup | Shared Terraform root and three configuration profiles | Review a common design and adapt explicit inputs per environment. |
| Clarify security ownership | Segmented network, scoped roles and selectable regional controls | Make service ownership and security decisions visible before deployment. |
| Control operating cost | Explicit NAT, logging, detection and retention selections | Evaluate the cost of the chosen controls with the documented assumptions. |

The buyer owns the AWS account, state, keys and operating decisions. Scope is one commercial AWS account and Region per state; multi-account landing-zone orchestration and application hosting are separate work.

### Can this change proceed under the approved plan?

A synthetic VPC creation passes. A replacement stops the deployment. In destroy mode, a plan that also creates or updates resources is rejected. Accepted plans print action counts without saving the plan JSON.

**Run locally** · Python 3.10+ · [Implementation](scripts/check_plan.py) · [Tests](tests/unit/test_plan_guard.py)

```sh
python -m unittest discover -s tests/unit -v
```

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
4. After acceptance planning, run the profile's deploy entry point in an authorized environment. Review its plan before approving any change.

[Configuration and outputs](docs/CONFIGURATION.md) · [Cost model](COST-ESTIMATION.md) · [Architecture decisions](architecture/decisions/README.md)

## Security and assurance

Application and data subnets receive no automatic public IPs. Data route tables receive no default Internet or NAT route. S3 uses server-side encryption and supports customer-managed keys. The audit CMK also covers CloudTrail, CloudWatch Logs and Config delivery when enabled. Role trust matches exact GitHub environment subjects, and saved plan artifacts are encrypted for separate reviewer and deployment recipients.

Follow the [threat model](docs/THREAT-MODEL.md) and [operations guide](docs/OPERATIONS.md) when preparing the account. The design maps to all six [AWS Well-Architected pillars](docs/WELL-ARCHITECTED.md). Review the [validation report](VALIDATION.md) for executed checks and release blockers.

The last recorded run passed five Terraform mock tests and five plan-guard unit tests. Checkov reported 14 failed checks and zero skips. Live AWS integration and hosted deployment approval await an authorized test. [Findings by rule](docs/SCAN-FINDINGS.md)

The baseline is scoped to a single commercial AWS account and Region per state. Account-level security services may already be managed centrally. Profile co-location requires ownership review. Workloads, multi-account aggregation, private endpoint policies tailored to applications and end-to-end AWS integration testing remain implementation work.

## Delivery and commercial enquiries

[Commercial brief and proposed pilot](COMMERCIAL-BRIEF.md) · [Compare the AWS solutions](https://github.com/emanuelgm1998-byte/emanuelgm1998-byte/blob/main/SOLUTIONS.md)

Use this repository to assess a cloud foundation implementation engagement. The source is an engineering candidate; production acceptance includes resolving or accepting the recorded policy findings and validating the design in the buyer's environment.

| Included in the repository | To agree and validate for production |
| --- | --- |
| Bootstrap, environment root and reusable Terraform modules | Account ownership, IAM policies and regional service ownership |
| Three profiles, Bash/PowerShell entry points and workflow definitions | Customer configuration, GitHub protections and controlled first deployment |
| Editable architecture, cost model and operating runbooks | Workload integration, recovery objectives and service delivery tests |
| Local tests, scanner findings and validation evidence | Security acceptance and remediation of outstanding findings |

**Evaluation path:** review the architecture and findings → select a profile and cost assumptions → agree integration and acceptance criteria → validate an authorized deployment.

[Commercial brief](docs/COMMERCIAL.md) · [Deployment guide](docs/DEPLOYMENT.md) · [License status](LICENSE)

The license notice grants no commercial use or redistribution rights. Final terms require an owner-approved agreement.

To scope the pilot, [contact Emanuel Gonzalez Michea](https://www.linkedin.com/in/emanuel-gonzalez-michea/) with the target account and Region, existing network/security ownership, audit requirements and a monthly operating-cost ceiling. Licensing, implementation, pricing and support are agreed separately; this repository includes no managed service or SLA.

## Author and credentials

**Emanuel Gonzalez Michea** · [LinkedIn](https://www.linkedin.com/in/emanuel-gonzalez-michea/) · [GitHub](https://github.com/emanuelgm1998-byte)

Select a badge to verify the credential on Credly.

<a href="https://www.credly.com/badges/c7b45e88-75bf-41cf-9637-da95e00c4543"><img src="assets/aws-developer.png" width="126" height="126" alt="AWS Certified Developer – Associate" title="AWS Certified Developer – Associate"></a>
<a href="https://www.credly.com/badges/896d0fff-96f8-4eb8-8428-bc3d9430b7ce"><img src="assets/security-plus.png" width="126" height="126" alt="CompTIA Security+ ce Certification" title="CompTIA Security+ ce Certification"></a>
