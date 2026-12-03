# Infrastructure tests

The executable [Terraform mock suite](../../terraform/environments/tests/profiles.tftest.hcl) resides inside its Terraform root to satisfy Terraform test discovery. It runs plan-only commands with a mock AWS provider. Run it through either validation script.
