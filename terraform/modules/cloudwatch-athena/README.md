# CloudWatch Athena Monitoring Module

This module provides comprehensive monitoring and alerting for Amazon Athena workgroups.

## Features

- ✅ CloudWatch dashboard with key Athena metrics
- ✅ Alarms for high data scanned (cost optimization)
- ✅ Alarms for long-running queries (performance monitoring)
- ✅ Query logging to CloudWatch Logs
- ✅ Customizable thresholds and retention
- ✅ SNS integration for notifications

## Usage

### Basic Monitoring

```hcl
module "athena_monitoring" {
  source = "./modules/cloudwatch-athena"

  workgroup_name = module.athena_workgroup.workgroup_name
  dashboard_name = "athena-troubleshooting-dashboard"
  aws_region     = "us-east-1"

  tags = {
    Environment = "production"
    Purpose     = "Query monitoring"
  }
}
```

### Advanced with Alarms and SNS

```hcl
resource "aws_sns_topic" "athena_alerts" {
  name = "athena-alerts"
}

module "athena_monitoring" {
  source = "./modules/cloudwatch-athena"

  workgroup_name                     = module.athena_workgroup.workgroup_name
  dashboard_name                     = "athena-production-dashboard"
  aws_region                         = "us-east-1"
  
  # Enable monitoring features
  create_dashboard       = true
  enable_alarms         = true
  enable_query_logging  = true

  # Alarm thresholds
  data_scanned_threshold_gb          = 50   # Alert if >50GB scanned
  execution_time_threshold_seconds   = 180  # Alert if >3 minutes
  
  # Alarm configuration
  alarm_period            = 300  # 5 minutes
  alarm_evaluation_periods = 2   # 2 consecutive periods
  alarm_actions           = [aws_sns_topic.athena_alerts.arn]

  # Log retention
  log_retention_days = 30

  tags = {
    Environment = "production"
    CostCenter  = "analytics"
  }
}
```

### Cost Optimization Focus

```hcl
module "athena_cost_monitoring" {
  source = "./modules/cloudwatch-athena"

  workgroup_name                     = module.athena_workgroup.workgroup_name
  dashboard_name                     = "athena-cost-optimization"
  
  # Aggressive cost monitoring
  data_scanned_threshold_gb          = 10   # Low threshold for cost control
  execution_time_threshold_seconds   = 60   # Quick alert for inefficient queries
  
  alarm_actions = [
    aws_sns_topic.cost_alerts.arn,
    aws_sns_topic.engineering_team.arn
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| workgroup_name | Name of Athena workgroup | string | - | yes |
| dashboard_name | Name of CloudWatch dashboard | string | - | yes |
| aws_region | AWS region | string | us-east-1 | no |
| create_dashboard | Create dashboard | bool | true | no |
| enable_alarms | Create alarms | bool | true | no |
| enable_query_logging | Enable query logging | bool | false | no |
| data_scanned_threshold_gb | Data scanned threshold (GB) | number | 100 | no |
| execution_time_threshold_seconds | Execution time threshold (sec) | number | 300 | no |
| alarm_period | Alarm evaluation period (sec) | number | 300 | no |
| alarm_evaluation_periods | Number of evaluation periods | number | 2 | no |
| alarm_actions | SNS topic ARNs for notifications | list(string) | [] | no |
| log_retention_days | CloudWatch Logs retention | number | 7 | no |
| tags | Resource tags | map(string) | {} | no |

## Outputs

| Name | Description |
|------|-------------|
| dashboard_arn | ARN of the CloudWatch dashboard |
| high_data_scanned_alarm_arn | ARN of high data scanned alarm |
| long_execution_alarm_arn | ARN of long execution alarm |
| log_group_name | Name of CloudWatch log group |
| log_group_arn | ARN of CloudWatch log group |

## Metrics Monitored

### Performance Metrics
- **DataScannedInBytes** - Total data scanned by queries
- **EngineExecutionTime** - Query execution time (engine only)
- **QueryPlanningTime** - Time spent planning queries
- **TotalExecutionTime** - Total query execution time

### Cost Metrics
- **DataScannedInBytes** - Primary cost driver for Athena

## Alarm Recommendations

### Production Environment
```hcl
data_scanned_threshold_gb = 100
execution_time_threshold_seconds = 300
alarm_evaluation_periods = 2
```

### Development Environment
```hcl
data_scanned_threshold_gb = 10
execution_time_threshold_seconds = 60
alarm_evaluation_periods = 1
```

### Cost-Sensitive Environment
```hcl
data_scanned_threshold_gb = 25
execution_time_threshold_seconds = 120
alarm_evaluation_periods = 1
alarm_actions = [sns_billing_alerts, sns_engineering]
```

## Cost Considerations

- **Dashboard**: ~$3/month for custom dashboards
- **Alarms**: First 10 alarms free, $0.10/alarm/month after
- **Logs**: $0.50/GB ingested, $0.03/GB stored/month
- **Benefit**: Identify expensive queries early → **Significant cost savings**

## Best Practices

1. **Start Conservative**: Begin with low thresholds, adjust based on actual usage
2. **Multiple Recipients**: Send critical alarms to both teams and individuals
3. **Log Retention**: Balance cost vs. debugging needs (7-30 days typical)
4. **Regular Review**: Review dashboards weekly to identify trends
5. **Query Optimization**: Use alarms to identify queries needing optimization
