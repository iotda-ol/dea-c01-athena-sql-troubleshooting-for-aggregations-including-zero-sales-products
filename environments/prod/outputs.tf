output "data_bucket_name" {
  description = "Name of the data bucket"
  value       = module.prod_data_lake.data_bucket_id
}

output "results_bucket_name" {
  description = "Name of the results bucket"
  value       = module.prod_data_lake.results_bucket_id
}

output "database_name" {
  description = "Name of the Glue database"
  value       = module.prod_data_lake.glue_database_name
}

output "workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = module.prod_data_lake.athena_workgroup_name
}

output "crawler_id" {
  description = "ID of the Glue crawler (if enabled)"
  value       = module.prod_data_lake.crawler_id
}

output "dashboard_arn" {
  description = "ARN of the CloudWatch dashboard (if enabled)"
  value       = module.prod_data_lake.dashboard_arn
}

output "user_role_arn" {
  description = "ARN of the user role (if created)"
  value       = module.prod_data_lake.user_role_arn
}

output "sns_topic_arn" {
  description = "ARN of the SNS alerts topic"
  value       = var.enable_monitoring ? aws_sns_topic.data_lake_alerts[0].arn : null
}

output "summary" {
  description = "Production environment summary"
  value       = module.prod_data_lake.data_lake_summary
}
