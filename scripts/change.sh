#!/usr/bin/env bash
set -euo pipefail
mode=${1:-}
profile=${2:-}
account=${3:-}
[[ $mode =~ ^(deploy|destroy)$ && $profile =~ ^(starter|professional|enterprise)$ && $account =~ ^[0-9]{12}$ ]] ||
  { echo "Usage: bash scripts/$mode.sh PROFILE EXPECTED_ACCOUNT_ID" >&2; exit 2; }
script_dir=$(cd "$(dirname "$0")" && pwd)
cd "$script_dir/../terraform/environments"
for tool in terraform aws python3; do command -v "$tool" >/dev/null || exit 127; done
[[ -f $profile/backend.hcl && -f $profile/foundation.tfvars ]] ||
  { echo "Copy backend and input examples for $profile." >&2; exit 2; }
if ! grep -Eq "^[[:space:]]*key[[:space:]]*=[[:space:]]*\"foundation/$profile/terraform\.tfstate\"[[:space:]]*$" "$profile/backend.hcl"; then
  echo "Backend key must match the selected profile." >&2
  exit 2
fi
identity=$(aws sts get-caller-identity --no-cli-pager --output text --query Account)
[[ $identity == "$account" ]] || { echo "Unexpected AWS account." >&2; exit 2; }
printf '[%s] %s %s in account %s\n' "$(date -u +%FT%TZ)" "$mode" "$profile" "$account"
export TF_DATA_DIR="$PWD/.terraform-$profile"
umask 077
plan_dir=$(mktemp -d "$PWD/.terraform-$profile-plan-XXXXXXXX")
plan="$plan_dir/change.tfplan"
trap 'rm -f -- "$plan"; rmdir -- "$plan_dir"' EXIT
terraform init -reconfigure -input=false -lockfile=readonly -backend-config="$profile/backend.hcl"
terraform validate
args=()
if [[ $mode == destroy ]]; then args+=(-destroy); fi
terraform plan "${args[@]}" -input=false -lock-timeout=5m -var-file="$profile/foundation.tfvars" -out="$plan"
terraform show -json "$plan" | python3 "$script_dir/check_plan.py" "$profile" "$account" "$mode"
expected="${mode^^} $profile $account"
read -r -p "Review the plan above. Type $expected: " confirmation
[[ $confirmation == "$expected" ]] || { echo "Change declined." >&2; exit 1; }
terraform apply -input=false -lock-timeout=5m "$plan"
