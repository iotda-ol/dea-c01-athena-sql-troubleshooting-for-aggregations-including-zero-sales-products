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

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
