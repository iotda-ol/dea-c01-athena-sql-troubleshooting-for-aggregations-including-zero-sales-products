output "data_bucket_name" {
  description = "Name of the data bucket"
  value       = module.dev_data_lake.data_bucket_id
}

output "results_bucket_name" {
  description = "Name of the results bucket"
  value       = module.dev_data_lake.results_bucket_id
}

output "database_name" {
  description = "Name of the Glue database"
  value       = module.dev_data_lake.glue_database_name
}

output "workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = module.dev_data_lake.athena_workgroup_name
}

output "user_role_arn" {
  description = "ARN of the user role (if created)"
  value       = module.dev_data_lake.user_role_arn
}

output "summary" {
  description = "Development environment summary"
  value       = module.dev_data_lake.data_lake_summary
}
