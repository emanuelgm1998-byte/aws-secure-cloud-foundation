#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export AWS_EC2_METADATA_DISABLED=true CHECKPOINT_DISABLE=1
terraform fmt -check -recursive terraform
for root in bootstrap environments; do
  terraform -chdir="terraform/$root" init -backend=false -input=false -lockfile=readonly
  terraform -chdir="terraform/$root" validate -no-color
  terraform -chdir="terraform/$root" test -no-color
done
python3 scripts/check_repo.py
