#!/bin/bash

# Upload Data Script
# Uploads sample data to S3 bucket created by Terraform

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
DATA_DIR="${PROJECT_ROOT}/data"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"

echo -e "${GREEN}==================================================================${NC}"
echo -e "${GREEN}Athena SQL Troubleshooting - Data Upload${NC}"
echo -e "${GREEN}==================================================================${NC}"
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed${NC}"
    echo "Please install AWS CLI from https://aws.amazon.com/cli/"
    exit 1
fi

# Check if data file exists
DATA_FILE="${DATA_DIR}/product_sales.csv"
if [ ! -f "$DATA_FILE" ]; then
    echo -e "${RED}Error: Data file not found at ${DATA_FILE}${NC}"
    exit 1
fi

# Get bucket name from Terraform outputs
cd "${TERRAFORM_DIR}"

if [ ! -f "terraform.tfstate" ]; then
    echo -e "${RED}Error: Terraform state not found${NC}"
    echo "Please run ./scripts/deploy.sh first to create the infrastructure"
    exit 1
fi

echo -e "${YELLOW}Retrieving S3 bucket name from Terraform...${NC}"
DATA_BUCKET=$(terraform output -raw data_bucket_name 2>/dev/null)

if [ -z "$DATA_BUCKET" ]; then
    echo -e "${RED}Error: Could not retrieve data bucket name from Terraform${NC}"
    echo "Make sure Terraform deployment completed successfully"
    exit 1
fi

echo -e "${GREEN}✓ Data bucket: ${DATA_BUCKET}${NC}"
echo ""

# Upload data
echo -e "${YELLOW}Uploading product_sales.csv to S3...${NC}"
S3_PATH="s3://${DATA_BUCKET}/product_sales/"

# Temporarily disable exit on error to handle upload failures gracefully
set +e
# Capture both stdout and stderr, and the exit code
UPLOAD_OUTPUT=$(aws s3 cp "${DATA_FILE}" "${S3_PATH}" 2>&1)
UPLOAD_EXIT_CODE=$?
# Re-enable exit on error
set -e

if [ $UPLOAD_EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}✓ Data uploaded successfully to ${S3_PATH}${NC}"
else
    echo -e "${RED}Error: Failed to upload data${NC}"
    echo -e "${RED}Exit code: ${UPLOAD_EXIT_CODE}${NC}"
    echo -e "${RED}Error details: ${UPLOAD_OUTPUT}${NC}"
    echo ""
    echo -e "${YELLOW}Common issues:${NC}"
    echo "- Bucket does not exist or was not created properly"
    echo "- AWS credentials don't have S3 write permissions"
    echo "- Network connectivity issues"
    echo "- Bucket in different region than configured"
    exit 1
fi

echo ""

# Verify upload
echo -e "${YELLOW}Verifying upload...${NC}"
aws s3 ls "${S3_PATH}"
echo -e "${GREEN}✓ Upload verified${NC}"
echo ""

echo -e "${GREEN}==================================================================${NC}"
echo -e "${GREEN}Data Upload Complete!${NC}"
echo -e "${GREEN}==================================================================${NC}"
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Open AWS Athena Console: https://console.aws.amazon.com/athena/"
echo "2. Select the workgroup created by Terraform"
echo "3. Run queries from the sql/examples/ directory"
echo "4. Compare results between incorrect and correct queries"
echo ""
echo -e "${GREEN}==================================================================${NC}"
