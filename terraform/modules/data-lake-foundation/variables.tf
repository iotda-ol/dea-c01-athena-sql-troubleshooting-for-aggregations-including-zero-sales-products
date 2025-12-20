variable "project_name" {
  description = "Name of the project (used in resource naming)"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "account_id" {
  description = "AWS Account ID (for unique bucket naming)"
  type        = string
}

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

# S3 Configuration
variable "enable_data_versioning" {
  description = "Enable versioning on the data bucket"
  type        = bool
  default     = true
}

variable "enable_lifecycle_policies" {
  description = "Enable lifecycle policies on results bucket"
  type        = bool
  default     = true
}

variable "results_retention_days" {
  description = "Days to retain query results before expiration"
  type        = number
  default     = 30
}

# Glue Configuration
variable "database_description" {
  description = "Description for the Glue database"
  type        = string
  default     = null
}

variable "glue_tables" {
  description = "Map of Glue table configurations"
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
  description = "Enable Glue Crawler for automatic schema discovery"
  type        = bool
  default     = false
}

variable "crawler_path" {
  description = "S3 path within data bucket for crawler to scan"
  type        = string
  default     = ""
}

variable "crawler_schedule" {
  description = "Cron expression for crawler schedule"
  type        = string
  default     = null
}

variable "crawler_exclusions" {
  description = "List of glob patterns to exclude from crawling"
  type        = list(string)
  default     = ["**/_temporary/**", "**/.spark/**", "**/_SUCCESS"]
}

variable "crawler_incremental" {
  description = "Use incremental crawling (CRAWL_NEW_FOLDERS_ONLY)"
  type        = bool
  default     = false
}

# Athena Configuration
variable "workgroup_description" {
  description = "Description for the Athena workgroup"
  type        = string
  default     = null
}

variable "athena_engine_version" {
  description = "Athena engine version"
  type        = string
  default     = null
}

variable "query_results_encryption" {
  description = "Encryption option for query results"
  type        = string
  default     = "SSE_S3"

  validation {
    condition     = contains(["SSE_S3", "SSE_KMS", "CSE_KMS"], var.query_results_encryption)
    error_message = "Must be SSE_S3, SSE_KMS, or CSE_KMS"
  }
}

# Monitoring Configuration
variable "enable_cloudwatch_metrics" {
  description = "Enable CloudWatch metrics for Athena workgroup"
  type        = bool
  default     = true
}

variable "enable_monitoring" {
  description = "Enable CloudWatch dashboard and monitoring"
  type        = bool
  default     = false
}

variable "enable_alarms" {
  description = "Enable CloudWatch alarms"
  type        = bool
  default     = false
}

variable "enable_query_logging" {
  description = "Enable query logging to CloudWatch Logs"
  type        = bool
  default     = false
}

variable "data_scanned_alarm_threshold_gb" {
  description = "Data scanned alarm threshold in GB"
  type        = number
  default     = 100
}

variable "execution_time_alarm_threshold_seconds" {
  description = "Query execution time alarm threshold in seconds"
  type        = number
  default     = 300
}

variable "alarm_sns_topic_arns" {
  description = "SNS topic ARNs for alarm notifications"
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention period in days"
  type        = number
  default     = 7
}

# IAM Configuration
variable "create_user_role" {
  description = "Create an IAM role for users to access the data lake"
  type        = bool
  default     = false
}

variable "user_role_principals" {
  description = "AWS principals allowed to assume the user role"
  type        = list(string)
  default     = []
}

variable "user_role_service_principals" {
  description = "Service principals allowed to assume the user role"
  type        = list(string)
  default     = []
}

variable "user_role_require_mfa" {
  description = "Require MFA for user role assumption"
  type        = bool
  default     = false
}

variable "allow_ctas_queries" {
  description = "Allow CTAS queries (write to data bucket)"
  type        = bool
  default     = false
}

# Tagging
variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}
