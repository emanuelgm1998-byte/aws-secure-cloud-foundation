# Security gates

Run the three scanners with `bash scripts/security-tools.sh checkov`, `bash scripts/security-tools.sh trivy` and `bash scripts/security-tools.sh gitleaks` from the repository root on Linux x86-64. Review [the validation report](../../VALIDATION.md) for triage. Checkov and the Trivy high/critical gate preserve failed exit status. The secret scan covers the current worktree. Before importing existing history, run a separate history scan with `gitleaks git --redact`.
