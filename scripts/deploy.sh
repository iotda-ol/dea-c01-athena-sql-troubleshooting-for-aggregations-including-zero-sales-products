#!/bin/bash

# Deploy Infrastructure Script
# Automates the Terraform deployment process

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

echo -e "${GREEN}==================================================================${NC}"
echo -e "${GREEN}Athena SQL Troubleshooting - Infrastructure Deployment${NC}"
echo -e "${GREEN}==================================================================${NC}"
echo ""

# Check if terraform is installed
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}Error: Terraform is not installed${NC}"
    echo "Please install Terraform from https://www.terraform.io/downloads"
    exit 1
fi

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed${NC}"
    echo "Please install AWS CLI from https://aws.amazon.com/cli/"
    exit 1
fi

# Check AWS credentials
echo -e "${YELLOW}Checking AWS credentials...${NC}"
if ! aws sts get-caller-identity &> /dev/null; then
    echo -e "${RED}Error: AWS credentials not configured${NC}"
    echo "Please run 'aws configure' to set up your credentials"
    exit 1
fi

AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
AWS_REGION=$(aws configure get region || echo "us-east-1")
echo -e "${GREEN}✓ AWS Account: ${AWS_ACCOUNT_ID}${NC}"
echo -e "${GREEN}✓ AWS Region: ${AWS_REGION}${NC}"
echo ""

# Navigate to Terraform directory
cd "${TERRAFORM_DIR}"

# Ask user which configuration to use
echo -e "${YELLOW}Which Terraform configuration would you like to deploy?${NC}"
echo "1. Legacy (original main.tf)"
echo "2. Modular (main-modular.tf - recommended)"
read -p "Enter choice [1 or 2] (default: 2): " CONFIG_CHOICE
CONFIG_CHOICE=${CONFIG_CHOICE:-2}

# Function to restore backups on failure
restore_backups() {
    echo -e "${YELLOW}Restoring backup files...${NC}"
    if [ -f "main-legacy-backup.tf" ]; then
        mv main-legacy-backup.tf main.tf
    fi
    if [ -f "outputs-legacy-backup.tf" ]; then
        mv outputs-legacy-backup.tf outputs.tf
    fi
    echo -e "${GREEN}✓ Backup files restored${NC}"
}

if [ "$CONFIG_CHOICE" = "2" ]; then
    echo -e "${GREEN}Using modular configuration${NC}"
    
    # Check if modular files exist
    if [ ! -f "main-modular.tf" ]; then
        echo -e "${RED}Error: main-modular.tf not found${NC}"
        echo "Make sure you're in the terraform/ directory"
        exit 1
    fi
    if [ ! -f "outputs-modular.tf" ]; then
        echo -e "${RED}Error: outputs-modular.tf not found${NC}"
        echo "Make sure you're in the terraform/ directory"
        exit 1
    fi
    
    # Backup existing files if they exist
    if [ -f "main.tf" ]; then
        mv main.tf main-legacy-backup.tf
    fi
    if [ -f "outputs.tf" ]; then
        mv outputs.tf outputs-legacy-backup.tf
    fi
    
    # Use modular files
    cp main-modular.tf main.tf
    cp outputs-modular.tf outputs.tf
    echo -e "${GREEN}✓ Configured to use modular infrastructure${NC}"
else
    echo -e "${GREEN}Using legacy configuration${NC}"
fi
echo ""

# Initialize Terraform
echo -e "${YELLOW}Initializing Terraform...${NC}"
if ! terraform init; then
    echo -e "${RED}Failed to initialize Terraform${NC}"
    if [ "$CONFIG_CHOICE" = "2" ]; then
        restore_backups
    fi
    exit 1
fi
echo -e "${GREEN}✓ Terraform initialized${NC}"
echo ""

# Format and validate
echo -e "${YELLOW}Formatting and validating Terraform code...${NC}"
terraform fmt -recursive
if ! terraform validate; then
    echo -e "${RED}Terraform validation failed${NC}"
    if [ "$CONFIG_CHOICE" = "2" ]; then
        restore_backups
    fi
    exit 1
fi
echo -e "${GREEN}✓ Terraform code validated${NC}"
echo ""

# Plan
echo -e "${YELLOW}Creating Terraform plan...${NC}"
if ! terraform plan -out=tfplan; then
    echo -e "${RED}Terraform plan failed${NC}"
    if [ "$CONFIG_CHOICE" = "2" ]; then
        restore_backups
    fi
    exit 1
fi
echo -e "${GREEN}✓ Terraform plan created${NC}"
echo ""

# Ask for confirmation
echo -e "${YELLOW}Review the plan above. Do you want to apply these changes?${NC}"
read -p "Type 'yes' to apply: " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo -e "${RED}Deployment cancelled${NC}"
    rm -f tfplan
    if [ "$CONFIG_CHOICE" = "2" ]; then
        restore_backups
    fi
    exit 0
fi

# Apply
echo -e "${YELLOW}Applying Terraform configuration...${NC}"
if ! terraform apply tfplan; then
    echo -e "${RED}Terraform apply failed${NC}"
    if [ "$CONFIG_CHOICE" = "2" ]; then
        restore_backups
    fi
    exit 1
fi
rm -f tfplan
echo -e "${GREEN}✓ Infrastructure deployed successfully!${NC}"
echo ""

# Display outputs
echo -e "${GREEN}==================================================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}==================================================================${NC}"
echo ""
echo -e "${YELLOW}Resource Information:${NC}"
terraform output
echo ""

# Save outputs to a file for other scripts to use
terraform output -json > "${SCRIPT_DIR}/.terraform-outputs.json"

echo -e "${GREEN}Next Steps:${NC}"
echo "1. Upload sample data: ./scripts/upload-data.sh"
echo "2. Run example queries in Athena console"
echo "3. Clean up when done: ./scripts/cleanup.sh"
echo ""
echo -e "${GREEN}==================================================================${NC}"
