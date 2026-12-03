variable "name" { type = string }
variable "enabled" { type = bool }
variable "flow_group" { type = string }
variable "alarm_topic_arn" { type = string }
variable "reject_threshold" { type = number }
resource "aws_cloudwatch_log_metric_filter" "rejected" {
  count          = var.enabled ? 1 : 0
  name           = "${var.name}-reject"
  log_group_name = var.flow_group
  pattern        = "[version, account_id, interface_id, srcaddr, dstaddr, srcport, dstport, protocol, packets, bytes, start, end, action = REJECT, log_status = OK]"
  metric_transformation {
    name          = "RejectedFlowRecords"
    namespace     = "Foundation/${var.name}"
    value         = "1"
    default_value = 0
  }
}
resource "aws_cloudwatch_metric_alarm" "rejected" {
  count               = var.enabled ? 1 : 0
  alarm_name          = "${var.name}-rejected-flows"
  alarm_description   = "Rejected flow records exceed the configured threshold. Check VPC Flow Logs."
  namespace           = "Foundation/${var.name}"
  metric_name         = aws_cloudwatch_log_metric_filter.rejected[0].metric_transformation[0].name
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  period              = 300
  statistic           = "Sum"
  threshold           = var.reject_threshold
  treat_missing_data  = "notBreaching"
  alarm_actions       = var.alarm_topic_arn == null ? [] : [var.alarm_topic_arn]
}
output "alarm_name" { value = one(aws_cloudwatch_metric_alarm.rejected[*].alarm_name) }
