variable "workgroup_name" {
  description = "Name of the Athena workgroup"
  type        = string
}

variable "workgroup_description" {
  description = "Description of the Athena workgroup"
  type        = string
  default     = ""
}

variable "output_location" {
  description = "S3 location for query results"
  type        = string
}

variable "enforce_workgroup_configuration" {
  description = "Enforce workgroup configuration settings"
  type        = bool
  default     = true
}

variable "publish_cloudwatch_metrics" {
  description = "Enable CloudWatch metrics for the workgroup"
  type        = bool
  default     = true
}

variable "encryption_option" {
  description = "Encryption option for query results (SSE_S3, SSE_KMS, CSE_KMS)"
  type        = string
  default     = "SSE_S3"
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption (required if encryption_option is SSE_KMS or CSE_KMS)"
  type        = string
  default     = null
}

variable "engine_version" {
  description = "Athena engine version. Valid values: 'Athena engine version 2', 'Athena engine version 3', or 'AUTO'"
  type        = string
  default     = null

  validation {
    condition     = var.engine_version == null || can(regex("^(AUTO|Athena engine version [23])$", var.engine_version))
    error_message = "The engine_version must be either 'AUTO', 'Athena engine version 2', or 'Athena engine version 3'."
  }
}

variable "tags" {
  description = "Tags to apply to the Athena workgroup"
  type        = map(string)
  default     = {}
}
