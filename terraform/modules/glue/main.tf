# Glue Module - Reusable Glue catalog resources

resource "aws_glue_catalog_database" "database" {
  name        = var.database_name
  description = var.database_description

  tags = var.tags
}

resource "aws_glue_catalog_table" "table" {
  for_each = var.tables

  name          = each.key
  database_name = aws_glue_catalog_database.database.name
  table_type    = "EXTERNAL_TABLE"

  parameters = each.value.parameters

  storage_descriptor {
    location      = each.value.location
    input_format  = each.value.input_format
    output_format = each.value.output_format

    ser_de_info {
      serialization_library = each.value.serde_library
      parameters            = each.value.serde_parameters
    }

    dynamic "columns" {
      for_each = each.value.columns
      content {
        name = columns.value.name
        type = columns.value.type
      }
    }
  }
}
