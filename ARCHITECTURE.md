# Architecture Overview - Modular Data Lake Infrastructure

This document provides a comprehensive overview of the modular Terraform architecture for AWS data lake infrastructure.

## Architecture Layers

The infrastructure is organized into distinct layers for maximum modularity and reusability:

```
┌─────────────────────────────────────────────────────────────────┐
│                      Application Layer                          │
│         (Users, Applications, BI Tools, ETL Jobs)               │
└────────────────────────┬────────────────────────────────────────┘
                         │
┌────────────────────────┴────────────────────────────────────────┐
│                    Composite Modules Layer                       │
│                                                                  │
│   ┌──────────────────────────────────────────────────────────┐ │
│   │         Data Lake Foundation Module                       │ │
│   │  (One module to deploy entire data lake infrastructure)  │ │
│   └──────────────────────────────────────────────────────────┘ │
└─────────────────────────┬───────────────────────────────────────┘
                          │
┌─────────────────────────┴───────────────────────────────────────┐
│                  Feature Modules Layer                           │
│                                                                  │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐           │
│  │ S3 Lifecycle │ │  CloudWatch  │ │Glue Crawler  │           │
│  │  Management  │ │   Athena     │ │  Discovery   │           │
│  └──────────────┘ └──────────────┘ └──────────────┘           │
│                                                                  │
│  ┌──────────────┐                                               │
│  │ IAM Athena   │                                               │
│  │    User      │                                               │
│  └──────────────┘                                               │
└─────────────────────────┬───────────────────────────────────────┘
                          │
┌─────────────────────────┴───────────────────────────────────────┐
│                   Core Modules Layer                             │
│                                                                  │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐           │
│  │      S3      │ │     Glue     │ │    Athena    │           │
│  │   Storage    │ │   Catalog    │ │   Queries    │           │
│  └──────────────┘ └──────────────┘ └──────────────┘           │
└─────────────────────────┬───────────────────────────────────────┘
                          │
┌─────────────────────────┴───────────────────────────────────────┐
│                    AWS Services Layer                            │
│                                                                  │
│  S3 • Glue • Athena • CloudWatch • IAM • SNS                    │
└──────────────────────────────────────────────────────────────────┘
```

## Module Hierarchy

### Level 1: Core Modules (Foundation)
**Purpose**: Basic AWS service wrappers with best practices

#### S3 Module
```hcl
module "bucket" {
  source = "./modules/s3"
  
  bucket_name         = "my-bucket"
  enable_versioning   = true
  enable_encryption   = true
  block_public_access = true
}
```

**Features**:
- Bucket creation with unique naming
- Versioning configuration
- Server-side encryption
- Public access blocking
- Tagging support

#### Glue Module
```hcl
module "catalog" {
  source = "./modules/glue"
  
  database_name = "my_database"
  tables = {
    my_table = { /* schema */ }
  }
}
```

**Features**:
- Database creation
- Multiple table support
- Dynamic column configuration
- SerDe configuration
- Partition support

#### Athena Module
```hcl
module "workgroup" {
  source = "./modules/athena"
  
  workgroup_name  = "my-workgroup"
  output_location = "s3://results-bucket/"
}
```

**Features**:
- Workgroup configuration
- Results encryption
- Engine version selection
- CloudWatch metrics
- Cost controls

### Level 2: Feature Modules (Enhancement)
**Purpose**: Add specific capabilities to core infrastructure

#### S3 Lifecycle Module
```hcl
module "lifecycle" {
  source    = "./modules/s3-lifecycle"
  bucket_id = module.bucket.bucket_id
  
  lifecycle_rules = [
    {
      id              = "archive-old-data"
      enabled         = true
      expiration_days = 90
      transitions = [
        { days = 30, storage_class = "GLACIER" }
      ]
    }
  ]
}
```

**Use Cases**:
- Cost optimization
- Compliance retention
- Data archival
- Storage tiering

#### CloudWatch Athena Module
```hcl
module "monitoring" {
  source = "./modules/cloudwatch-athena"
  
  workgroup_name = module.workgroup.workgroup_name
  dashboard_name = "athena-dashboard"
  enable_alarms  = true
}
```

**Use Cases**:
- Query performance monitoring
- Cost tracking
- Alert on expensive queries
- Operational dashboards

#### Glue Crawler Module
```hcl
module "crawler" {
  source = "./modules/glue-crawler"
  
  crawler_name  = "my-crawler"
  database_name = module.catalog.database_name
  s3_targets    = ["s3://bucket/data/"]
  schedule      = "cron(0 2 * * ? *)"
}
```

**Use Cases**:
- Automatic schema discovery
- Schema evolution handling
- Partition detection
- New data source integration

#### IAM Athena User Module
```hcl
module "user_role" {
  source = "./modules/iam-athena-user"
  
  role_name          = "analyst-role"
  workgroup_arns     = [module.workgroup.workgroup_arn]
  s3_data_buckets    = [module.bucket.bucket_id]
  user_role_principals = ["arn:aws:iam::123456789012:user/analyst"]
}
```

**Use Cases**:
- Least-privilege access
- Cross-account access
- Service role creation
- MFA enforcement

### Level 3: Composite Modules (Complete Solutions)
**Purpose**: Deploy entire data lake with one module

#### Data Lake Foundation Module
```hcl
module "data_lake" {
  source = "./modules/data-lake-foundation"
  
  project_name = "analytics"
  environment  = "prod"
  account_id   = "123456789012"
  
  # Optional features
  enable_monitoring = true
  enable_crawler    = true
  create_user_role  = true
}
```

**Includes**:
- ✅ S3 data bucket
- ✅ S3 results bucket
- ✅ Lifecycle policies
- ✅ Glue database
- ✅ Glue tables (configurable)
- ✅ Glue crawler (optional)
- ✅ Athena workgroup
- ✅ CloudWatch monitoring (optional)
- ✅ IAM roles (optional)

**Benefits**:
- Single-module deployment
- Pre-configured best practices
- Consistent configuration
- Easy to replicate across environments

## Environment Architecture

### Multi-Environment Strategy

```
┌─────────────────────────────────────────────────────────────┐
│  Development Environment                                     │
│  • Low cost settings                                         │
│  • No versioning                                             │
│  • No monitoring                                             │
│  • Short retention (7 days)                                  │
│  • Relaxed permissions                                       │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│  Staging Environment                                         │
│  • Medium cost settings                                      │
│  • Versioning enabled                                        │
│  • Basic monitoring                                          │
│  • Medium retention (14 days)                                │
│  • Standard permissions                                      │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│  Production Environment                                      │
│  • High reliability                                          │
│  • Versioning + lifecycle                                    │
│  • Full monitoring + alarms                                  │
│  • Long retention (30+ days)                                 │
│  • Strict security + MFA                                     │
└─────────────────────────────────────────────────────────────┘
```

### Environment Configuration Pattern

Each environment follows this structure:
```
environments/{env}/
├── main.tf           # Module invocation with env-specific settings
├── variables.tf      # Environment variables
├── outputs.tf        # Environment outputs
├── terraform.tfvars  # Actual values (gitignored)
└── README.md         # Environment documentation
```

## Data Flow Architecture

### Query Execution Flow

```
User/Application
       │
       ▼
   IAM Role ───────────── ① Authentication
       │
       ▼
 Athena Workgroup ──────── ② Query Submission
       │
       ├─► Glue Catalog ── ③ Schema Lookup
       │
       ├─► S3 Data ──────── ④ Data Scan
       │
       └─► S3 Results ───── ⑤ Results Storage
       │
       ▼
  CloudWatch ────────────── ⑥ Metrics & Logs
       │
       ▼
   SNS Alerts ────────────── ⑦ Cost/Performance Alerts
```

### Data Lifecycle Flow

```
Raw Data Upload
       │
       ▼
   S3 Data Bucket
       │
       ├─► Glue Crawler ───► Auto Schema Discovery
       │        │
       │        ▼
       │   Glue Catalog ───► Table Metadata
       │
       ├─► Lifecycle Policy
       │        │
       │        ├─► 30 days → STANDARD_IA
       │        ├─► 90 days → GLACIER
       │        └─► 365 days → Delete
       │
       ▼
  Query Results
       │
       ▼
 S3 Results Bucket
       │
       └─► Lifecycle Policy
                │
                ├─► 7 days → INTELLIGENT_TIERING
                └─► 30 days → Delete
```

## Security Architecture

### Defense in Depth

```
┌─────────────────────────────────────────────────────────┐
│  Layer 1: Network                                        │
│  • VPC Endpoints (optional)                              │
│  • Private Subnets                                       │
│  • Security Groups                                       │
└─────────────────────────────────────────────────────────┘
         │
┌─────────────────────────────────────────────────────────┐
│  Layer 2: IAM                                            │
│  • Least-privilege roles                                 │
│  • MFA requirement                                       │
│  • Temporary credentials                                 │
│  • Service principals                                    │
└─────────────────────────────────────────────────────────┘
         │
┌─────────────────────────────────────────────────────────┐
│  Layer 3: Encryption                                     │
│  • S3: SSE-S3 or SSE-KMS                                 │
│  • Athena: Encrypted results                             │
│  • Transit: HTTPS only                                   │
└─────────────────────────────────────────────────────────┘
         │
┌─────────────────────────────────────────────────────────┐
│  Layer 4: Access Control                                 │
│  • S3: Block public access                               │
│  • Workgroup: Enforce settings                           │
│  • Bucket policies                                       │
└─────────────────────────────────────────────────────────┘
         │
┌─────────────────────────────────────────────────────────┐
│  Layer 5: Monitoring                                     │
│  • CloudTrail: Audit logs                                │
│  • CloudWatch: Metrics & alarms                          │
│  • GuardDuty: Threat detection                           │
└─────────────────────────────────────────────────────────┘
```

## Cost Optimization Architecture

### Multi-Tier Strategy

**Hot Data** (< 30 days)
- S3 Standard
- Frequent access
- Fast retrieval
- Higher cost

**Warm Data** (30-90 days)
- S3 Standard-IA or Intelligent Tiering
- Occasional access
- Quick retrieval
- Medium cost

**Cold Data** (90-365 days)
- S3 Glacier
- Rare access
- Hours retrieval
- Low cost

**Archive Data** (1+ years)
- S3 Glacier Deep Archive
- Compliance only
- 12+ hours retrieval
- Lowest cost

### Cost Monitoring

```
CloudWatch Metrics
       │
       ├─► Data Scanned (primary cost)
       ├─► Query Count
       ├─► Execution Time
       └─► Storage Used
              │
              ▼
       Cost Alarms
              │
              ├─► Daily threshold
              ├─► Monthly threshold
              └─► Trend analysis
                     │
                     ▼
                SNS Alerts
                     │
                     └─► Engineering + Finance teams
```

## Scalability Architecture

The modular design supports horizontal and vertical scaling:

### Horizontal Scaling
- **Multiple Workgroups**: Separate workgroups for different teams/apps
- **Multiple Databases**: Organize by domain or team
- **Multiple Buckets**: Separate by data classification
- **Multiple Environments**: Dev, staging, prod isolation

### Vertical Scaling
- **Athena Engine**: Upgrade to v3 for better performance
- **S3 Performance**: Use prefixes for parallel operations
- **Partitioning**: Add partitions to Glue tables
- **Compression**: Use columnar formats (Parquet, ORC)

## Disaster Recovery Architecture

### Backup Strategy
```
Primary Region (us-east-1)
       │
       ├─► S3 Versioning (enabled)
       ├─► Cross-Region Replication (optional)
       └─► Glue Catalog Backup (AWS Backup)
              │
              ▼
       Secondary Region (us-west-2)
              │
              └─► Standby infrastructure (Terraform)
```

### Recovery Procedures
1. **Data Loss**: Restore from S3 versions
2. **Schema Loss**: Restore from Glue catalog backup
3. **Regional Failure**: Failover to secondary region
4. **Accidental Deletion**: Terraform recreate resources

## Module Dependency Graph

```
data-lake-foundation
├─── requires: aws_caller_identity (data source)
│
├─── includes: s3 (data bucket)
│    └─── creates: aws_s3_bucket
│         ├─── aws_s3_bucket_versioning
│         ├─── aws_s3_bucket_encryption
│         └─── aws_s3_bucket_public_access_block
│
├─── includes: s3 (results bucket)
│    └─── (same as above)
│
├─── includes: s3-lifecycle (optional)
│    └─── creates: aws_s3_bucket_lifecycle_configuration
│
├─── includes: glue
│    └─── creates: aws_glue_catalog_database
│         └─── aws_glue_catalog_table (multiple)
│
├─── includes: glue-crawler (optional)
│    └─── creates: aws_glue_crawler
│         ├─── aws_iam_role
│         └─── aws_iam_role_policy
│
├─── includes: athena
│    └─── creates: aws_athena_workgroup
│
├─── includes: cloudwatch-athena (optional)
│    └─── creates: aws_cloudwatch_dashboard
│         ├─── aws_cloudwatch_metric_alarm (multiple)
│         └─── aws_cloudwatch_log_group
│
└─── includes: iam-athena-user (optional)
     └─── creates: aws_iam_role
          └─── aws_iam_policy (multiple)
```

## Best Practices Summary

### Module Design
✅ Single responsibility principle  
✅ Comprehensive variable validation  
✅ Detailed documentation  
✅ Meaningful outputs  
✅ Consistent naming  

### Security
✅ Encryption by default  
✅ Public access blocked  
✅ Least-privilege IAM  
✅ MFA for production  
✅ Audit logging enabled  

### Cost Optimization
✅ Lifecycle policies  
✅ Storage tiering  
✅ Results expiration  
✅ Query cost monitoring  
✅ Resource tagging  

### Operational Excellence
✅ Multi-environment support  
✅ Comprehensive monitoring  
✅ Automated alerting  
✅ Clear documentation  
✅ Disaster recovery plan  

---

**For detailed module documentation**, see `/terraform/modules/README.md`  
**For environment setup**, see `/environments/README.md`  
**For migration help**, see `/MIGRATION_GUIDE.md`
