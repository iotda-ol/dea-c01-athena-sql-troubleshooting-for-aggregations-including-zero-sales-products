#!/bin/bash

# Run Query Script
# Executes SQL queries in Athena and displays results

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"
SQL_DIR="${PROJECT_ROOT}/sql"

echo -e "${GREEN}==================================================================${NC}"
echo -e "${GREEN}Athena SQL Troubleshooting - Query Execution${NC}"
echo -e "${GREEN}==================================================================${NC}"
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed${NC}"
    exit 1
fi

# Check if jq is installed for JSON parsing
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}Warning: jq is not installed. Results will be in raw JSON format${NC}"
    echo "Install jq for better formatting: https://stedolan.github.io/jq/"
    echo ""
fi

# Get Athena configuration from Terraform outputs
cd "${TERRAFORM_DIR}"

if [ ! -f "terraform.tfstate" ]; then
    echo -e "${RED}Error: Terraform state not found${NC}"
    echo "Please run ./scripts/deploy.sh first"
    exit 1
fi

echo -e "${YELLOW}Retrieving Athena configuration...${NC}"
DATABASE=$(terraform output -raw glue_database_name 2>/dev/null)
WORKGROUP=$(terraform output -raw athena_workgroup_name 2>/dev/null)
RESULTS_BUCKET=$(terraform output -raw athena_results_bucket_name 2>/dev/null)

if [ -z "$DATABASE" ] || [ -z "$WORKGROUP" ] || [ -z "$RESULTS_BUCKET" ]; then
    echo -e "${RED}Error: Could not retrieve Athena configuration${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Database: ${DATABASE}${NC}"
echo -e "${GREEN}✓ Workgroup: ${WORKGROUP}${NC}"
echo -e "${GREEN}✓ Results Location: s3://${RESULTS_BUCKET}/query-results/${NC}"
echo ""

# List available queries
echo -e "${YELLOW}Available example queries:${NC}"
echo ""
select SQL_FILE in "${SQL_DIR}/examples/"*.sql "Custom query file" "Exit"; do
    case $SQL_FILE in
        "Exit")
            echo "Exiting..."
            exit 0
            ;;
        "Custom query file")
            read -p "Enter path to SQL file: " CUSTOM_FILE
            if [ ! -f "$CUSTOM_FILE" ]; then
                echo -e "${RED}Error: File not found${NC}"
                exit 1
            fi
            SQL_FILE="$CUSTOM_FILE"
            break
            ;;
        *)
            if [ -n "$SQL_FILE" ]; then
                break
            fi
            ;;
    esac
done

echo ""
echo -e "${BLUE}Selected query: $(basename "$SQL_FILE")${NC}"
echo ""

# Show query contents
echo -e "${YELLOW}Query contents:${NC}"
echo -e "${BLUE}------------------------------------------------------------------${NC}"
cat "$SQL_FILE"
echo -e "${BLUE}------------------------------------------------------------------${NC}"
echo ""

read -p "Execute this query? (yes/no): " EXECUTE
if [ "$EXECUTE" != "yes" ]; then
    echo "Query execution cancelled"
    exit 0
fi

# Execute query
echo -e "${YELLOW}Executing query in Athena...${NC}"

QUERY_STRING=$(cat "$SQL_FILE")
OUTPUT_LOCATION="s3://${RESULTS_BUCKET}/query-results/"

EXECUTION_ID=$(aws athena start-query-execution \
    --query-string "$QUERY_STRING" \
    --query-execution-context Database="$DATABASE" \
    --result-configuration OutputLocation="$OUTPUT_LOCATION" \
    --work-group "$WORKGROUP" \
    --query 'QueryExecutionId' \
    --output text)

echo -e "${GREEN}✓ Query submitted. Execution ID: ${EXECUTION_ID}${NC}"
echo ""

# Wait for query to complete
echo -e "${YELLOW}Waiting for query to complete...${NC}"

while true; do
    STATUS=$(aws athena get-query-execution \
        --query-execution-id "$EXECUTION_ID" \
        --query 'QueryExecution.Status.State' \
        --output text)
    
    if [ "$STATUS" = "SUCCEEDED" ]; then
        echo -e "${GREEN}✓ Query completed successfully${NC}"
        break
    elif [ "$STATUS" = "FAILED" ] || [ "$STATUS" = "CANCELLED" ]; then
        echo -e "${RED}Query ${STATUS}${NC}"
        aws athena get-query-execution \
            --query-execution-id "$EXECUTION_ID" \
            --query 'QueryExecution.Status.StateChangeReason' \
            --output text
        exit 1
    fi
    
    echo -n "."
    sleep 2
done

echo ""

# Get query results
echo -e "${YELLOW}Fetching results...${NC}"

if command -v jq &> /dev/null; then
    # Pretty print with jq if available
    aws athena get-query-results \
        --query-execution-id "$EXECUTION_ID" \
        --output json | jq -r '
            .ResultSet.Rows[] | 
            .Data | 
            map(.VarCharValue // "NULL") | 
            @tsv
        ' | column -t -s $'\t'
else
    # Raw JSON output
    aws athena get-query-results \
        --query-execution-id "$EXECUTION_ID" \
        --output json
fi

echo ""

# Show query statistics
echo -e "${YELLOW}Query Statistics:${NC}"
aws athena get-query-execution \
    --query-execution-id "$EXECUTION_ID" \
    --query 'QueryExecution.Statistics' \
    --output table

echo ""
echo -e "${GREEN}==================================================================${NC}"
echo -e "${GREEN}Query Execution Complete!${NC}"
echo -e "${GREEN}==================================================================${NC}"
