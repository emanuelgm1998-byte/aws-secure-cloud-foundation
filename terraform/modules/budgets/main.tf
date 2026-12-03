variable "name" { type = string }
variable "budget" {
  type     = object({ amount_usd = number, emails = set(string) })
  nullable = true
  validation {
    condition     = var.budget == null ? true : var.budget.amount_usd > 0 && length(var.budget.emails) >= 1 && length(var.budget.emails) <= 10 && alltrue([for email in var.budget.emails : can(regex("^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$", email))])
    error_message = "Set a positive budget and one to ten valid recipient addresses."
  }
}
resource "aws_budgets_budget" "this" {
  count        = var.budget == null ? 0 : 1
  name         = "${var.name}-account-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.budget.amount_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"
  dynamic "notification" {
    for_each = { ACTUAL = 80, FORECASTED = 100 }
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value
      threshold_type             = "PERCENTAGE"
      notification_type          = notification.key
      subscriber_email_addresses = sort(tolist(var.budget.emails))
    }
  }
}
output "budget_name" { value = one(aws_budgets_budget.this[*].name) }
