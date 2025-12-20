output "role_arn" {
  description = "ARN of the IAM role"
  value       = var.create_role ? aws_iam_role.athena_user[0].arn : null
}

output "role_name" {
  description = "Name of the IAM role"
  value       = var.create_role ? aws_iam_role.athena_user[0].name : null
}

output "role_id" {
  description = "ID of the IAM role"
  value       = var.create_role ? aws_iam_role.athena_user[0].id : null
}

output "athena_query_policy_arn" {
  description = "ARN of the Athena query policy"
  value       = var.create_role ? aws_iam_policy.athena_query[0].arn : null
}

output "glue_catalog_policy_arn" {
  description = "ARN of the Glue catalog policy"
  value       = var.create_role && var.allow_glue_access ? aws_iam_policy.glue_catalog[0].arn : null
}

output "s3_access_policy_arn" {
  description = "ARN of the S3 access policy"
  value       = var.create_role ? aws_iam_policy.s3_access[0].arn : null
}

output "cloudwatch_logs_policy_arn" {
  description = "ARN of the CloudWatch Logs policy"
  value       = var.create_role && var.allow_cloudwatch_logs ? aws_iam_policy.cloudwatch_logs[0].arn : null
}
