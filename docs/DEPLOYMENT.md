# Deployment runbook

Use a designated AWS administrator for bootstrap, an AWS CLI session based on IAM Identity Center for local execution, or separate GitHub OIDC roles. Run offline validation first and resolve acceptance items in the [validation report](../VALIDATION.md).

## 1. Preflight

- Select an AWS commercial partition account and Region. Confirm two standard AZs available to the account, VPC quota, overlap with connected networks, globally unique state and audit bucket names, and service availability.
- Inventory existing GitHub OIDC provider, CloudTrail trails, AWS Config recorders, GuardDuty detectors and Security Hub CSPM. Import only with a separate reviewed import plan and the existing administrator's approval. Account-level services should have a single Terraform owner across states.
- Install Terraform 1.17.1, AWS CLI v2, Python 3.10+ and Bash or PowerShell. Keep local input files, state and plans private. Check AWS caller with `aws sts get-caller-identity`.

## 2. Bootstrap, in a future authorized session

Copy `terraform/bootstrap/bootstrap.tfvars.example` to `bootstrap.tfvars` in that directory. Set account, region and unique bucket. To enable GitHub roles, create and review the two customer-managed permissions policies per profile, then set their ARNs and exact repository identity. Supply the ARN of an existing GitHub issuer provider where present.

To require customer-managed encryption of state and lock files, set `state_kms_key_arn` to an existing same-account, same-Region key. Keep S3 Bucket Keys off for this state bucket so KMS grants can scope access to exact object ARNs. Permit the necessary S3-mediated KMS operations in the key policy. Set the matching `kms_key_id` in each local backend file and `STATE_KMS_KEY_ARN` in both GitHub environments. Review retained S3 object versions and encryption during any key migration.

From the repository root, initialize `terraform -chdir=terraform/bootstrap init -lockfile=readonly`, then run `terraform -chdir=terraform/bootstrap plan -var-file=bootstrap.tfvars -out=bootstrap.tfplan`. Review the saved plan and explicitly authorize `terraform -chdir=terraform/bootstrap apply bootstrap.tfplan`. Secure and back up bootstrap state separately using a pre-existing company state service or encrypted restricted backup. Keep the foundation state store outside the lifecycle of its workload stacks.

## 3. Configure a profile and deploy locally

Copy the two sample files inside the selected profile to `foundation.tfvars` and `backend.hcl`. Set the bucket from bootstrap, bucket Region and exact sample key. Keep profile keys separate from each other. Follow [configuration](CONFIGURATION.md).

Run `bash scripts/deploy.sh starter ACCOUNT_ID` or `pwsh -File scripts/deploy.ps1 -Profile starter -AccountId ACCOUNT_ID` with the actual expected account. The script checks caller identity, initializes the backend, validates Terraform, generates a saved plan, blocks deletes and replacements, and prompts for a profile- and account-specific confirmation. A stale saved plan must be regenerated and reviewed. Windows and Linux plan binaries are local to their respective runs.

## 4. Configure GitHub Actions, if authorized

- Use a private repository. Protect `main` and require Terraform CI and all security scan jobs. Restrict the six GitHub environments to the protected branch. Set at least one required independent reviewer and prevent self-review for each `deploy-PROFILE` environment. Ensure your GitHub plan supports these protections for private repos before enabling AWS trust.
- Set environment variables `AWS_ACCOUNT_ID`, `AWS_REGION`, `STATE_BUCKET` and `STATE_REGION` for each pair of environments. Set `AWS_PLAN_ROLE_ARN` in `plan-PROFILE` and `AWS_DEPLOY_ROLE_ARN` in `deploy-PROFILE`. Store the profile HCL as `FOUNDATION_TFVARS` in the plan environment's GitHub secrets. No AWS credentials are stored.
- Generate separate RSA certificates and keys for reviewers and deployment under your key-management procedure. Use at least 3072-bit RSA with OpenSSL 3. Set `PLAN_REVIEW_CERT_PEM` and `PLAN_DEPLOY_CERT_PEM` in the plan environment as public variables. Set `PLAN_DEPLOY_CERT_PEM` and the automation-compatible private key `PLAN_DEPLOY_KEY_PEM` in the protected deploy environment. Reviewers retain their private key in a separate approved store. Rotate both recipient pairs through controlled environment changes. The private keys are used for artifact encryption and decryption, and AWS credentials come from OIDC.
- Dispatch **Terraform plan** for a preview or **Terraform deploy** for a deployable plan. The deploy run makes a fresh plan, then pauses at the protected environment. Download the encrypted `review.tfplan.cms` artifact in a restricted workspace. Open it with `openssl cms -decrypt -binary -inform DER -in review.tfplan.cms -recip reviewer-cert.pem -inkey reviewer-key.pem -out review.tfplan`. Compare the plaintext SHA-256 with the run summary and use `terraform show -no-color review.tfplan` at the exact workflow revision after local provider initialization. Approve only the matching run/profile and delete your plaintext copy after review.
- After approval, the apply job checks the target and plaintext digest, then applies that same binary using the deployment role. The artifact expires after one day. Logs expose resource addresses, actions and the digest. Plan inputs can still include sensitive values after decryption.

[Role permission design](IAM-POLICIES.md) · [Operations and decommissioning](OPERATIONS.md)
