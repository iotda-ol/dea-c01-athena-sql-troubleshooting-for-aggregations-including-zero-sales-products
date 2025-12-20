output "crawler_id" {
  description = "ID of the Glue crawler"
  value       = aws_glue_crawler.crawler.id
}

output "crawler_arn" {
  description = "ARN of the Glue crawler"
  value       = aws_glue_crawler.crawler.arn
}

output "crawler_name" {
  description = "Name of the Glue crawler"
  value       = aws_glue_crawler.crawler.name
}

output "iam_role_arn" {
  description = "ARN of the IAM role used by the crawler"
  value       = var.create_iam_role ? aws_iam_role.crawler_role[0].arn : var.iam_role_arn
}

output "iam_role_name" {
  description = "Name of the IAM role used by the crawler"
  value       = var.create_iam_role ? aws_iam_role.crawler_role[0].name : null
}
