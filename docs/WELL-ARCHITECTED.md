# AWS Well-Architected alignment

| Pillar | Design decision | Customer implementation review |
| --- | --- | --- |
| Operational Excellence | Shared Terraform, locked state and recorded change approval | Define ownership, drift review, service delivery tests and operational SLIs. |
| Security | Segmentation, default deny, encrypted state/logs and OIDC | Review scoped policies, SCPs, workload egress and incident escalation. |
| Reliability | Two AZs, separate routing and optional per-AZ NAT | Test AZ failure, retained log recovery and application RTO/RPO. State remains regional. |
| Performance Efficiency | VPC gateway endpoint and independently deployable workloads | Baseline traffic, pick endpoint/NAT patterns and measure service latency. |
| Cost Optimization | Cost opt-ins, retention controls, and account budget alerts | Track cost allocation and resize monitoring coverage as usage changes. |
| Sustainability | No idle workload and no default NAT | Review data retention, endpoint count and AZ traffic for actual usage. |

Use the [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html) with workload owners. This mapping is an engineering self-assessment.
