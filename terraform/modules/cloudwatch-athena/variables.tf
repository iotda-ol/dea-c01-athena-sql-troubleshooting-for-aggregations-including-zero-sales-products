variable "workgroup_name" {
  description = "Name of the Athena workgroup to monitor"
  type        = string
}

variable "dashboard_name" {
  description = "Name of the CloudWatch dashboard"
  type        = string
}

variable "create_dashboard" {
  description = "Whether to create a CloudWatch dashboard"
  type        = bool
  default     = true
}

variable "enable_alarms" {
  description = "Whether to create CloudWatch alarms"
  type        = bool
  default     = true
}

variable "enable_query_logging" {
  description = "Whether to enable query logging to CloudWatch Logs"
  type        = bool
  default     = false
}

variable "data_scanned_threshold_gb" {
  description = "Threshold in GB for data scanned alarm"
  type        = number
  default     = 100
}

variable "execution_time_threshold_seconds" {
  description = "Threshold in seconds for query execution time alarm"
  type        = number
  default     = 300
}

variable "alarm_period" {
  description = "Period in seconds for alarm evaluation"
  type        = number
  default     = 300
}

variable "alarm_evaluation_periods" {
  description = "Number of periods for alarm evaluation"
  type        = number
  default     = 2
}

variable "alarm_actions" {
  description = "List of ARNs to notify when alarm triggers"
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  description = "Number of days to retain query logs"
  type        = number
  default     = 7

  validation {
    condition = contains([
      1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180,
      365, 400, 545, 731, 1827, 3653
    ], var.log_retention_days)
    error_message = "Log retention must be a valid CloudWatch Logs retention period"
  }
}

variable "aws_region" {
  description = "AWS region for the dashboard"
  type        = string
  default     = "us-east-1"
}

variable "tags" {
  description = "Tags to apply to CloudWatch resources"
  type        = map(string)
  default     = {}
}
