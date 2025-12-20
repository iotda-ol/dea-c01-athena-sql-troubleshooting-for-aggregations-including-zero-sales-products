# Glue Module

Reusable Terraform module for creating AWS Glue catalog resources (databases and tables).

## Features

- Configurable database creation
- Support for multiple tables with different schemas
- Dynamic column definitions
- Custom SerDe configuration
- Tagging support

## Usage

```hcl
module "glue_catalog" {
  source = "./modules/glue"

  database_name        = "my_sales_db"
  database_description = "Sales data catalog"

  tables = {
    product_sales = {
      location      = "s3://my-bucket/product_sales/"
      input_format  = "org.apache.hadoop.mapred.TextInputFormat"
      output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"
      serde_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"
      serde_parameters = {
        "field.delim"           = ","
        "serialization.format"  = ","
      }
      parameters = {
        "classification"         = "csv"
        "skip.header.line.count" = "1"
      }
      columns = [
        { name = "product_id", type = "int" },
        { name = "product_name", type = "string" },
        { name = "quantity", type = "int" }
      ]
    }
  }

  tags = {
    Environment = "dev"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| database_name | Name of the Glue catalog database | `string` | n/a | yes |
| database_description | Description of the Glue catalog database | `string` | `""` | no |
| tables | Map of table configurations | `map(object)` | `{}` | no |
| tags | Tags to apply to Glue resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| database_name | Name of the Glue catalog database |
| database_arn | ARN of the Glue catalog database |
| table_names | Names of all created tables |
