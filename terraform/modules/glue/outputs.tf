output "database_name" {
  description = "Name of the Glue catalog database"
  value       = aws_glue_catalog_database.database.name
}

output "database_arn" {
  description = "ARN of the Glue catalog database"
  value       = aws_glue_catalog_database.database.arn
}

output "table_names" {
  description = "Names of all created tables"
  value       = { for k, v in aws_glue_catalog_table.table : k => v.name }
}
