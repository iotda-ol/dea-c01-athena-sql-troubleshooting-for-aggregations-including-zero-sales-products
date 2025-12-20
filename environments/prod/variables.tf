variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "dea-athena-demo"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

# Glue Configuration
variable "glue_tables" {
  description = "Glue table configurations"
  type = map(object({
    location          = string
    input_format      = string
    output_format     = string
    serde_library     = string
    serde_parameters  = map(string)
    parameters        = map(string)
    columns = list(object({
      name = string
      type = string
    }))
  }))
  default = {}
}

# Crawler Configuration
variable "enable_crawler" {
  description = "Enable Glue Crawler"
  type        = bool
  default     = false
}

variable "crawler_path" {
  description = "S3 path for crawler"
  type        = string
  default     = ""
}

variable "crawler_schedule" {
  description = "Crawler schedule (cron expression)"
  type        = string
  default     = "cron(0 2 * * ? *)"  # Daily at 2 AM
}

variable "crawler_exclusions" {
  description = "Crawler exclusion patterns"
  type        = list(string)
  default     = ["**/_temporary/**", "**/.spark/**", "**/_SUCCESS"]
}

# Monitoring Configuration
variable "enable_monitoring" {
  description = "Enable CloudWatch monitoring"
  type        = bool
  default     = true
}

variable "enable_alarms" {
  description = "Enable CloudWatch alarms"
  type        = bool
  default     = true
}

variable "enable_query_logging" {
  description = "Enable query logging"
  type        = bool
  default     = true
}

variable "data_scanned_alarm_threshold_gb" {
  description = "Data scanned alarm threshold in GB"
  type        = number
  default     = 50
}

variable "execution_time_alarm_threshold_seconds" {
  description = "Query execution time alarm threshold in seconds"
  type        = number
  default     = 180
}

# Athena Configuration
variable "athena_engine_version" {
  description = "Athena engine version"
  type        = string
  default     = "Athena engine version 3"
}

variable "query_results_encryption" {
  description = "Encryption for query results"
  type        = string
  default     = "SSE_S3"
}

# IAM Configuration
variable "create_user_role" {
  description = "Create IAM role for users"
  type        = bool
  default     = false
}

variable "user_role_principals" {
  description = "AWS principals allowed to assume the user role"
  type        = list(string)
  default     = []
}

# Tagging
variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
