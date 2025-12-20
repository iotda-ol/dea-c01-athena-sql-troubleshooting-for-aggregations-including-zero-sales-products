# Athena Module - Reusable Athena workgroup configuration

resource "aws_athena_workgroup" "workgroup" {
  name        = var.workgroup_name
  description = var.workgroup_description

  configuration {
    enforce_workgroup_configuration    = var.enforce_workgroup_configuration
    publish_cloudwatch_metrics_enabled = var.publish_cloudwatch_metrics

    result_configuration {
      output_location = var.output_location

      dynamic "encryption_configuration" {
        for_each = var.encryption_option != null ? [1] : []
        content {
          encryption_option = var.encryption_option
          kms_key           = contains(["SSE_KMS", "CSE_KMS"], var.encryption_option) ? var.kms_key_arn : null
        }
      }
    }

    dynamic "engine_version" {
      for_each = var.engine_version != null ? [1] : []
      content {
        selected_engine_version = var.engine_version
      }
    }
  }

  tags = var.tags
}
