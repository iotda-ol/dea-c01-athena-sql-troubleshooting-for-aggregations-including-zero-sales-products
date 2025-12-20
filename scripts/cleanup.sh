#!/bin/bash

# Cleanup Script
# Destroys all Terraform-managed resources

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"

echo -e "${RED}==================================================================${NC}"
echo -e "${RED}Athena SQL Troubleshooting - Infrastructure Cleanup${NC}"
echo -e "${RED}==================================================================${NC}"
echo ""

# Warning message
echo -e "${YELLOW}WARNING: This will DELETE all resources created by Terraform!${NC}"
echo -e "${YELLOW}This includes:${NC}"
echo "  - S3 buckets and their contents"
echo "  - Glue catalog database and tables"
echo "  - Athena workgroup"
echo ""
echo -e "${RED}This action CANNOT be undone!${NC}"
echo ""

read -p "Are you sure you want to continue? Type 'yes' to confirm: " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo -e "${GREEN}Cleanup cancelled${NC}"
    exit 0
fi

# Navigate to Terraform directory
cd "${TERRAFORM_DIR}"

if [ ! -f "terraform.tfstate" ]; then
    echo -e "${YELLOW}No Terraform state found. Nothing to clean up.${NC}"
    exit 0
fi

# Get bucket names before destroying
echo -e "${YELLOW}Retrieving bucket names...${NC}"
DATA_BUCKET=$(terraform output -raw data_bucket_name 2>/dev/null || echo "")
ATHENA_BUCKET=$(terraform output -raw athena_results_bucket_name 2>/dev/null || echo "")

# Empty S3 buckets (required before Terraform can delete them)
if [ -n "$DATA_BUCKET" ]; then
    echo -e "${YELLOW}Emptying data bucket: ${DATA_BUCKET}${NC}"
    aws s3 rm "s3://${DATA_BUCKET}" --recursive 2>/dev/null || true
    echo -e "${GREEN}✓ Data bucket emptied${NC}"
fi

if [ -n "$ATHENA_BUCKET" ]; then
    echo -e "${YELLOW}Emptying Athena results bucket: ${ATHENA_BUCKET}${NC}"
    aws s3 rm "s3://${ATHENA_BUCKET}" --recursive 2>/dev/null || true
    echo -e "${GREEN}✓ Athena results bucket emptied${NC}"
fi

echo ""

# Destroy infrastructure
echo -e "${YELLOW}Destroying Terraform-managed infrastructure...${NC}"
terraform destroy -auto-approve

echo ""
echo -e "${GREEN}==================================================================${NC}"
echo -e "${GREEN}Cleanup Complete!${NC}"
echo -e "${GREEN}==================================================================${NC}"
echo ""
echo "All resources have been destroyed."
echo "You can safely delete this project directory if desired."
echo ""
