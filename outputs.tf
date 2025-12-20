output "data_bucket_name" {
  description = "Name of the S3 bucket containing source data"
  value       = aws_s3_bucket.data_bucket.id
}

output "athena_results_bucket_name" {
  description = "Name of the S3 bucket for Athena query results"
  value       = aws_s3_bucket.athena_results.id
}

output "glue_database_name" {
  description = "Name of the Glue catalog database"
  value       = aws_glue_catalog_database.sales_db.name
}

output "glue_table_name" {
  description = "Name of the Glue catalog table"
  value       = aws_glue_catalog_table.product_sales.name
}

output "athena_workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = aws_athena_workgroup.troubleshooting_workgroup.name
}

output "data_upload_path" {
  description = "S3 path where data should be uploaded"
  value       = "s3://${aws_s3_bucket.data_bucket.id}/product_sales/"
}
