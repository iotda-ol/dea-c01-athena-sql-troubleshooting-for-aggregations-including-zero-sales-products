# CloudWatch Athena Module - Monitoring and metrics for Athena workgroups
# This module creates CloudWatch dashboards and alarms for Athena query monitoring

resource "aws_cloudwatch_dashboard" "athena_dashboard" {
  count          = var.create_dashboard ? 1 : 0
  dashboard_name = var.dashboard_name

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/Athena", "DataScannedInBytes", { stat = "Sum", label = "Data Scanned" }],
            [".", "EngineExecutionTime", { stat = "Average", label = "Execution Time" }],
            [".", "QueryPlanningTime", { stat = "Average", label = "Planning Time" }],
            [".", "TotalExecutionTime", { stat = "Average", label = "Total Time" }]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          title   = "Athena Query Performance"
          period  = 300
        }
      },
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/Athena", "QueryState", { stat = "Sum", label = "Query Count" }]
          ]
          view    = "singleValue"
          region  = var.aws_region
          title   = "Total Queries"
          period  = 3600
        }
      }
    ]
  })
}

resource "aws_cloudwatch_metric_alarm" "high_data_scanned" {
  count               = var.enable_alarms ? 1 : 0
  alarm_name          = "${var.workgroup_name}-high-data-scanned"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "DataScannedInBytes"
  namespace           = "AWS/Athena"
  period              = var.alarm_period
  statistic           = "Sum"
  threshold           = var.data_scanned_threshold_gb * 1024 * 1024 * 1024
  alarm_description   = "This metric monitors Athena data scanned"
  alarm_actions       = var.alarm_actions

  dimensions = {
    WorkGroup = var.workgroup_name
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "long_query_execution" {
  count               = var.enable_alarms ? 1 : 0
  alarm_name          = "${var.workgroup_name}-long-execution"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "TotalExecutionTime"
  namespace           = "AWS/Athena"
  period              = var.alarm_period
  statistic           = "Average"
  threshold           = var.execution_time_threshold_seconds * 1000
  alarm_description   = "This metric monitors Athena query execution time"
  alarm_actions       = var.alarm_actions

  dimensions = {
    WorkGroup = var.workgroup_name
  }

  tags = var.tags
}

resource "aws_cloudwatch_log_group" "athena_logs" {
  count             = var.enable_query_logging ? 1 : 0
  name              = "/aws/athena/${var.workgroup_name}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}
