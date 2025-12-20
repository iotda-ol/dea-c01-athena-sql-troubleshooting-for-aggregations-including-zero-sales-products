variable "database_name" {
  description = "Name of the Glue catalog database"
  type        = string
}

variable "database_description" {
  description = "Description of the Glue catalog database"
  type        = string
  default     = ""
}

variable "tables" {
  description = "Map of table configurations"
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

variable "tags" {
  description = "Tags to apply to Glue resources"
  type        = map(string)
  default     = {}
}
