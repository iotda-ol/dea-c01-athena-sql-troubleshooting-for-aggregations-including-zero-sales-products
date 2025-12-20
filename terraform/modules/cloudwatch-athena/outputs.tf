output "dashboard_arn" {
  description = "ARN of the CloudWatch dashboard"
  value       = var.create_dashboard ? aws_cloudwatch_dashboard.athena_dashboard[0].dashboard_arn : null
}

output "high_data_scanned_alarm_arn" {
  description = "ARN of the high data scanned alarm"
  value       = var.enable_alarms ? aws_cloudwatch_metric_alarm.high_data_scanned[0].arn : null
}

output "long_execution_alarm_arn" {
  description = "ARN of the long execution alarm"
  value       = var.enable_alarms ? aws_cloudwatch_metric_alarm.long_query_execution[0].arn : null
}

output "log_group_name" {
  description = "Name of the CloudWatch log group"
  value       = var.enable_query_logging ? aws_cloudwatch_log_group.athena_logs[0].name : null
}

output "log_group_arn" {
  description = "ARN of the CloudWatch log group"
  value       = var.enable_query_logging ? aws_cloudwatch_log_group.athena_logs[0].arn : null
}
