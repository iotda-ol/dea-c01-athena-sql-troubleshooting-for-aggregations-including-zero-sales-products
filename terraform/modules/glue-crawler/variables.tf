variable "crawler_name" {
  description = "Name of the Glue crawler"
  type        = string
}

variable "database_name" {
  description = "Name of the Glue database to populate"
  type        = string
}

variable "crawler_description" {
  description = "Description of the Glue crawler"
  type        = string
  default     = ""
}

variable "create_iam_role" {
  description = "Whether to create a new IAM role for the crawler"
  type        = bool
  default     = true
}

variable "iam_role_arn" {
  description = "ARN of existing IAM role (used if create_iam_role is false)"
  type        = string
  default     = null
}

variable "s3_targets" {
  description = "List of S3 paths to crawl (e.g., s3://bucket/path/)"
  type        = list(string)
  default     = []
}

variable "s3_exclusions" {
  description = "List of glob patterns to exclude from S3 crawling"
  type        = list(string)
  default     = []
}

variable "jdbc_targets" {
  description = "List of JDBC targets to crawl"
  type = list(object({
    connection_name = string
    path            = string
    exclusions      = optional(list(string), [])
  }))
  default = []
}

variable "catalog_targets" {
  description = "List of catalog targets to crawl"
  type = list(object({
    database_name = string
    tables        = list(string)
  }))
  default = []
}

variable "schedule" {
  description = "Cron expression for crawler schedule (e.g., 'cron(0 12 * * ? *)')"
  type        = string
  default     = null
}

variable "schema_change_delete_behavior" {
  description = "Behavior when table/partition is deleted from data source"
  type        = string
  default     = "LOG"

  validation {
    condition     = contains(["LOG", "DELETE_FROM_DATABASE", "DEPRECATE_IN_DATABASE"], var.schema_change_delete_behavior)
    error_message = "Must be one of: LOG, DELETE_FROM_DATABASE, DEPRECATE_IN_DATABASE"
  }
}

variable "schema_change_update_behavior" {
  description = "Behavior when schema changes in data source"
  type        = string
  default     = "UPDATE_IN_DATABASE"

  validation {
    condition     = contains(["LOG", "UPDATE_IN_DATABASE"], var.schema_change_update_behavior)
    error_message = "Must be one of: LOG, UPDATE_IN_DATABASE"
  }
}

variable "recrawl_behavior" {
  description = "Whether to crawl entire dataset or only changes"
  type        = string
  default     = "CRAWL_EVERYTHING"

  validation {
    condition     = contains(["CRAWL_EVERYTHING", "CRAWL_NEW_FOLDERS_ONLY"], var.recrawl_behavior)
    error_message = "Must be one of: CRAWL_EVERYTHING, CRAWL_NEW_FOLDERS_ONLY"
  }
}

variable "table_prefix" {
  description = "Prefix to add to table names created by the crawler"
  type        = string
  default     = null
}

variable "configuration" {
  description = "JSON configuration for the crawler"
  type        = any
  default     = null
}

variable "tags" {
  description = "Tags to apply to crawler resources"
  type        = map(string)
  default     = {}
}
