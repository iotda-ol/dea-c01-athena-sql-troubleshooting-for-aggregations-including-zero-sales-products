output "lifecycle_configuration_id" {
  description = "ID of the lifecycle configuration"
  value       = aws_s3_bucket_lifecycle_configuration.lifecycle.id
}

output "bucket_id" {
  description = "ID of the bucket with lifecycle configuration"
  value       = var.bucket_id
}
