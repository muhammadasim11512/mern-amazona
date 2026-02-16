#!/bin/bash
set -e

echo "🚀 MERN Amazona - Infrastructure Deployment Script"
echo "=================================================="

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check prerequisites
echo -e "\n${YELLOW}Checking prerequisites...${NC}"

command -v terraform >/dev/null 2>&1 || { echo -e "${RED}Terraform is required but not installed.${NC}" >&2; exit 1; }
command -v aws >/dev/null 2>&1 || { echo -e "${RED}AWS CLI is required but not installed.${NC}" >&2; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo -e "${RED}kubectl is required but not installed.${NC}" >&2; exit 1; }

echo -e "${GREEN}✓ All prerequisites met${NC}"

# Navigate to terraform directory
cd terraform

# Initialize Terraform
echo -e "\n${YELLOW}Initializing Terraform...${NC}"
terraform init

# Plan
echo -e "\n${YELLOW}Creating Terraform plan...${NC}"
terraform plan -out=tfplan

# Confirm
echo -e "\n${YELLOW}Ready to deploy infrastructure. This will create:${NC}"
echo "  - VPC with public/private subnets"
echo "  - EKS cluster with spot instances"
echo "  - ECR repository"
echo "  - IAM users and policies"
echo ""
read -p "Do you want to proceed? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo -e "${RED}Deployment cancelled${NC}"
    exit 0
fi

# Apply
echo -e "\n${YELLOW}Deploying infrastructure...${NC}"
terraform apply tfplan

# Save outputs
echo -e "\n${YELLOW}Saving outputs...${NC}"
terraform output -json > ../outputs.json

# Configure kubectl
echo -e "\n${YELLOW}Configuring kubectl...${NC}"
CLUSTER_NAME=$(terraform output -raw cluster_name)
AWS_REGION=$(terraform output -raw region)
aws eks update-kubeconfig --region $AWS_REGION --name $CLUSTER_NAME

# Display important information
echo -e "\n${GREEN}✓ Infrastructure deployed successfully!${NC}"
echo -e "\n${YELLOW}Important Information:${NC}"
echo "================================"
echo "ECR Repository: $(terraform output -raw ecr_repository_url)"
echo "EKS Cluster: $(terraform output -raw cluster_name)"
echo "Region: $(terraform output -raw region)"
echo ""
echo -e "${YELLOW}GitLab CI/CD Credentials:${NC}"
echo "AWS_ACCESS_KEY_ID: $(terraform output -raw gitlab_ci_access_key_id)"
echo "AWS_SECRET_ACCESS_KEY: $(terraform output -raw gitlab_ci_secret_access_key)"
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Add the above credentials to GitLab CI/CD variables"
echo "2. Configure MongoDB Atlas and add MONGODB_URI to GitLab"
echo "3. Add other required secrets to GitLab CI/CD variables"
echo "4. Push code to GitLab to trigger the pipeline"
echo ""
echo "For detailed instructions, see DEPLOYMENT.md"
