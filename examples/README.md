# Workload integration points

Read the root `network` output through an approved configuration handoff. Keep each workload in a separate state. Apply explicit security groups owned by the workload and configure TLS and logging according to the application.

| Workload | Attachment and controls |
| --- | --- |
| Application Load Balancer | Use both public subnets for Internet-facing access or both app subnets for an internal ALB. Allow HTTPS from approved origins and route targets to app groups only. Add deletion protection and access logging as appropriate. |
| EC2 | Use an app subnet with no public IP, IMDSv2 required, encrypted EBS and Session Manager via controlled egress or required interface endpoints. |
| ECS Fargate | Use both app subnets with public IP assignment disabled. Supply approved HTTPS egress to ECR, S3, CloudWatch Logs and Secrets Manager dependencies or their private endpoints. Split execution and task roles. |
| RDS | Use a DB subnet group composed of both data subnets. Permit only the correct port and source app group. Enable SSL enforcement, backup, storage encryption and deletion protection. |
| CloudFront | Use TLS with an ACM certificate in us-east-1 for custom names and securely restrict origin access. For an S3 origin use Origin Access Control. The audit bucket is reserved for log delivery. |
| AWS WAF | Use regional Web ACL for ALB, or CLOUDFRONT scope in us-east-1 for CloudFront. Review rule capacity, exceptions, logging and operating costs. |

For private workload access, design AWS service interface endpoints, their policies and DNS explicitly. The foundation endpoint is an optional S3 gateway endpoint for app subnets.
