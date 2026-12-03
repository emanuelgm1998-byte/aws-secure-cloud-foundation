variable "name" { type = string }
variable "region" { type = string }
variable "cidr" {
  type = string
  validation {
    condition     = try(cidrnetmask(var.cidr) != "" && tonumber(split("/", var.cidr)[1]) >= 16 && tonumber(split("/", var.cidr)[1]) <= 25, false)
    error_message = "Use an IPv4 VPC CIDR with prefix /16 through /25."
  }
}
variable "zones" {
  type = list(string)
  validation {
    condition     = length(var.zones) == 2 && length(distinct(var.zones)) == 2
    error_message = "Specify two distinct availability zones."
  }
}
variable "nat" {
  type = string
  validation {
    condition     = contains(["none", "single", "per_az"], var.nat)
    error_message = "NAT must be none, single or per_az."
  }
}
variable "s3_endpoint" { type = bool }
locals {
  tiers = ["public", "app", "data"]
  slots = merge([for i, tier in local.tiers : {
    for j, zone in var.zones : "${tier}-${j}" => { tier = tier, zone = zone, index = i * 2 + j }
  }]...)
  nat_slots = { for k, v in local.slots : k => v if v.tier == "public" && (var.nat == "per_az" || (var.nat == "single" && k == "public-0")) }
}
resource "aws_vpc" "this" {
  cidr_block           = var.cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = var.name }
}
resource "aws_default_security_group" "quarantine" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.name}-default-deny" }
}
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = var.name }
}
resource "aws_subnet" "tier" {
  for_each                = local.slots
  vpc_id                  = aws_vpc.this.id
  availability_zone       = each.value.zone
  cidr_block              = cidrsubnet(aws_vpc.this.cidr_block, 3, each.value.index)
  map_public_ip_on_launch = false
  tags                    = { Name = "${var.name}-${each.key}", Tier = each.value.tier }
  lifecycle {
    precondition {
      condition     = trimsuffix(each.value.zone, substr(each.value.zone, -1, 1)) == var.region && can(regex("^[a-z]+-[a-z]+-[0-9]+[a-z]$", each.value.zone))
      error_message = "Select standard availability zones in the configured region."
    }
  }
}
resource "aws_route_table" "tier" {
  for_each = local.slots
  vpc_id   = aws_vpc.this.id
  tags     = { Name = "${var.name}-${each.key}" }
}
resource "aws_route_table_association" "tier" {
  for_each       = local.slots
  subnet_id      = aws_subnet.tier[each.key].id
  route_table_id = aws_route_table.tier[each.key].id
}
resource "aws_route" "internet" {
  for_each               = toset(["public-0", "public-1"])
  route_table_id         = aws_route_table.tier[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}
resource "aws_eip" "nat" {
  for_each = local.nat_slots
  domain   = "vpc"
  tags     = { Name = "${var.name}-${each.key}" }
}
resource "aws_nat_gateway" "this" {
  for_each      = local.nat_slots
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.tier[each.key].id
  depends_on    = [aws_route.internet]
  tags          = { Name = "${var.name}-${each.key}" }
}
resource "aws_route" "app" {
  for_each               = var.nat == "none" ? toset([]) : toset(["app-0", "app-1"])
  route_table_id         = aws_route_table.tier[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[var.nat == "single" ? "public-0" : replace(each.key, "app", "public")].id
}
resource "aws_vpc_endpoint" "s3" {
  count             = var.s3_endpoint ? 1 : 0
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [for k, v in aws_route_table.tier : v.id if startswith(k, "app-")]
  tags              = { Name = "${var.name}-s3" }
}
resource "aws_security_group" "tier" {
  for_each    = toset(["app", "data"])
  name        = "${var.name}-${each.key}"
  description = "Default deny workload attachment group for ${each.key}"
  vpc_id      = aws_vpc.this.id
  tags        = { Name = "${var.name}-${each.key}" }
}
output "vpc_id" { value = aws_vpc.this.id }
output "subnets" {
  value = { for tier in local.tiers : tier => [for j in range(2) : aws_subnet.tier["${tier}-${j}"].id] }
}
output "security_groups" { value = { for k, v in aws_security_group.tier : k => v.id } }
output "internet_route_tables" { value = sort(keys(aws_route.internet)) }
output "nat_route_tables" { value = sort(keys(aws_route.app)) }
output "nat_count" { value = length(aws_nat_gateway.this) }
