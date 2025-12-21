variable "create_role" {
  description = "Whether to create the IAM role and policies"
  type        = bool
  default     = true
}

variable "role_name" {
  description = "Name of the IAM role"
  type        = string
}

variable "role_path" {
  description = "Path for the IAM role"
  type        = string
  default     = "/"
}

variable "aws_principals" {
  description = "List of AWS principal ARNs allowed to assume the role"
  type        = list(string)
  default     = []
}

variable "service_principals" {
  description = "List of AWS service principals allowed to assume the role"
  type        = list(string)
  default     = []
}

variable "require_mfa" {
  description = "Require MFA for role assumption"
  type        = bool
  default     = false
}

variable "max_session_duration" {
  description = "Maximum session duration in seconds (3600-43200)"
  type        = number
  default     = 3600

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200
    error_message = "Session duration must be between 3600 and 43200 seconds"
  }
}

variable "workgroup_arns" {
  description = "List of Athena workgroup ARNs to grant access to"
  type        = list(string)
  default     = ["*"]
}

variable "glue_catalog_arns" {
  description = "List of Glue catalog resource ARNs"
  type        = list(string)
  default     = ["*"]
}

variable "s3_data_buckets" {
  description = "List of S3 bucket names containing data to query"
  type        = list(string)
  default     = []
}

variable "s3_results_buckets" {
  description = "List of S3 bucket names for query results"
  type        = list(string)
  default     = []
}

variable "allow_s3_write_to_data" {
  description = "Allow write access to data buckets (for CTAS queries)"
  type        = bool
  default     = false
}

variable "allow_glue_access" {
  description = "Allow access to Glue Data Catalog"
  type        = bool
  default     = true
}

variable "allow_cloudwatch_logs" {
  description = "Allow writing to CloudWatch Logs"
  type        = bool
  default     = false
}

variable "additional_policy_arns" {
  description = "List of additional policy ARNs to attach to the role"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to IAM resources"
  type        = map(string)
  default     = {}
}
