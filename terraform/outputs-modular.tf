output "data_bucket_name" {
  description = "Name of the S3 bucket containing source data"
  value       = module.data_bucket.bucket_name
}

output "athena_results_bucket_name" {
  description = "Name of the S3 bucket for Athena query results"
  value       = module.athena_results_bucket.bucket_name
}

output "glue_database_name" {
  description = "Name of the Glue catalog database"
  value       = module.glue_catalog.database_name
}

output "glue_table_names" {
  description = "Names of all Glue catalog tables"
  value       = module.glue_catalog.table_names
}

output "athena_workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = module.athena_workgroup.workgroup_name
}

output "data_upload_path" {
  description = "S3 path where data should be uploaded"
  value       = "s3://${module.data_bucket.bucket_name}/product_sales/"
}
