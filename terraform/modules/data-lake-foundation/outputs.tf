# S3 Outputs
output "data_bucket_id" {
  description = "ID of the data bucket"
  value       = module.data_bucket.bucket_id
}

output "data_bucket_arn" {
  description = "ARN of the data bucket"
  value       = module.data_bucket.bucket_arn
}

output "results_bucket_id" {
  description = "ID of the results bucket"
  value       = module.results_bucket.bucket_id
}

output "results_bucket_arn" {
  description = "ARN of the results bucket"
  value       = module.results_bucket.bucket_arn
}

# Glue Outputs
output "glue_database_name" {
  description = "Name of the Glue database"
  value       = module.glue_catalog.database_name
}

output "glue_database_arn" {
  description = "ARN of the Glue database"
  value       = module.glue_catalog.database_arn
}

output "glue_table_names" {
  description = "Names of all Glue tables"
  value       = module.glue_catalog.table_names
}

output "crawler_id" {
  description = "ID of the Glue crawler (if enabled)"
  value       = var.enable_crawler ? module.glue_crawler[0].crawler_id : null
}

output "crawler_arn" {
  description = "ARN of the Glue crawler (if enabled)"
  value       = var.enable_crawler ? module.glue_crawler[0].crawler_arn : null
}

# Athena Outputs
output "athena_workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = module.athena_workgroup.workgroup_name
}

output "athena_workgroup_arn" {
  description = "ARN of the Athena workgroup"
  value       = module.athena_workgroup.workgroup_arn
}

output "athena_workgroup_id" {
  description = "ID of the Athena workgroup"
  value       = module.athena_workgroup.workgroup_id
}

# Monitoring Outputs
output "dashboard_arn" {
  description = "ARN of the CloudWatch dashboard (if enabled)"
  value       = var.enable_monitoring ? module.cloudwatch_monitoring[0].dashboard_arn : null
}

output "log_group_name" {
  description = "Name of the CloudWatch log group (if enabled)"
  value       = var.enable_monitoring && var.enable_query_logging ? module.cloudwatch_monitoring[0].log_group_name : null
}

# IAM Outputs
output "user_role_arn" {
  description = "ARN of the user IAM role (if created)"
  value       = var.create_user_role ? module.user_role[0].role_arn : null
}

output "user_role_name" {
  description = "Name of the user IAM role (if created)"
  value       = var.create_user_role ? module.user_role[0].role_name : null
}

# Summary Output
output "data_lake_summary" {
  description = "Summary of the data lake infrastructure"
  value = {
    project_name     = var.project_name
    environment      = var.environment
    data_bucket      = module.data_bucket.bucket_id
    results_bucket   = module.results_bucket.bucket_id
    database         = module.glue_catalog.database_name
    workgroup        = module.athena_workgroup.workgroup_name
    crawler_enabled  = var.enable_crawler
    monitoring_enabled = var.enable_monitoring
    user_role_created = var.create_user_role
  }
}
