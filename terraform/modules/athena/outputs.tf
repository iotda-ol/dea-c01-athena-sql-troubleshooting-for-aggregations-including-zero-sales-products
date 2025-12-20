output "workgroup_name" {
  description = "Name of the Athena workgroup"
  value       = aws_athena_workgroup.workgroup.name
}

output "workgroup_id" {
  description = "ID of the Athena workgroup"
  value       = aws_athena_workgroup.workgroup.id
}

output "workgroup_arn" {
  description = "ARN of the Athena workgroup"
  value       = aws_athena_workgroup.workgroup.arn
}
