output "data_bucket_name" {
  value = module.basic_data_lake.data_bucket_id
}

output "results_bucket_name" {
  value = module.basic_data_lake.results_bucket_id
}

output "database_name" {
  value = module.basic_data_lake.glue_database_name
}

output "workgroup_name" {
  value = module.basic_data_lake.athena_workgroup_name
}
