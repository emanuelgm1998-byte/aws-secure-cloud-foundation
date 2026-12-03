mock_provider "aws" {
  mock_data "aws_partition" {
    defaults = { partition = "aws", dns_suffix = "amazonaws.com" }
  }
}
variables {
  foundation = {
    account_id = "000000000000"
    profile    = "starter"
    region     = "us-east-1"
    name       = "mock"
    cidr       = "10.40.0.0/16"
    zones      = ["us-east-1a", "us-east-1b"]
  }
}
run "starter_segmentation" {
  command = plan
  assert {
    condition     = alltrue([for tier in values(output.network.subnets) : length(tier) == 2]) && module.networking.nat_count == 0
    error_message = "Starter must have two subnets per tier and no NAT."
  }
  assert {
    condition     = join(",", module.networking.internet_route_tables) == "public-0,public-1" && length(module.networking.nat_route_tables) == 0 && output.audit.bucket == null
    error_message = "Only public route tables may have an Internet route and disabled audit creates no bucket."
  }
}
run "enterprise_features_and_nat" {
  command = plan
  variables {
    foundation = {
      account_id   = "000000000000"
      profile      = "enterprise"
      region       = "us-east-1"
      name         = "mock"
      cidr         = "10.42.0.0/16"
      zones        = ["us-east-1a", "us-east-1b"]
      nat          = "per_az"
      s3_endpoint  = true
      trail        = true
      flow         = true
      kms          = true
      config       = true
      guardduty    = true
      security_hub = true
      monitoring   = true
      budget       = { amount_usd = 100, emails = ["billing@example.invalid"] }
    }
  }
  assert {
    condition     = module.networking.nat_count == 2 && join(",", module.networking.nat_route_tables) == "app-0,app-1" && output.governance.alarm == "mock-enterprise-rejected-flows"
    error_message = "Enterprise NAT must be limited to app route tables and monitoring enabled."
  }
  assert {
    condition     = output.governance.config == "mock-enterprise" && output.governance.budget == "mock-enterprise-account-monthly" && output.audit.flow_group == "/foundation/mock-enterprise/flow"
    error_message = "Enterprise governance and flow logging must be configured."
  }
}
run "professional_audit" {
  command = plan
  variables {
    foundation = {
      account_id  = "000000000000"
      profile     = "professional"
      region      = "us-east-1"
      name        = "mock"
      cidr        = "10.41.0.0/16"
      zones       = ["us-east-1a", "us-east-1b"]
      s3_endpoint = true
      trail       = true
      flow        = true
      kms         = true
      monitoring  = true
    }
  }
  assert {
    condition     = output.audit.flow_group == "/foundation/mock-professional/flow" && output.governance.alarm == "mock-professional-rejected-flows" && output.governance.config == null && module.networking.nat_count == 0
    error_message = "Professional enables audit and monitoring while leaving Config and NAT disabled."
  }
}
run "monitoring_without_flow_is_rejected" {
  command = plan
  variables {
    foundation = {
      account_id = "000000000000"
      profile    = "professional"
      region     = "us-east-1"
      name       = "mock"
      cidr       = "10.41.0.0/16"
      zones      = ["us-east-1a", "us-east-1b"]
      monitoring = true
    }
  }
  expect_failures = [var.foundation]
}
