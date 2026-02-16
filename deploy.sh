#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() { echo -e "${BLUE}ℹ️  $1${NC}"; }
print_success() { echo -e "${GREEN}✅ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
print_error() { echo -e "${RED}❌ $1${NC}"; }

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

echo -e "${GREEN}"
cat << "EOF"
╔══════════════════════════════════════════════════════════════╗
║     MERN AMAZONA - COMPLETE DEPLOYMENT AUTOMATION            ║
║     Two-Container Architecture (Frontend + Backend)          ║
╚══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

# Step 0: Prerequisites Check
print_info "Step 0: Checking prerequisites..."

if ! command_exists aws; then
    print_error "AWS CLI not found. Install: https://aws.amazon.com/cli/"
    exit 1
fi

if ! command_exists terraform; then
    print_error "Terraform not found. Install: https://www.terraform.io/downloads"
    exit 1
fi

if ! command_exists kubectl; then
    print_error "kubectl not found. Install: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

if ! command_exists git; then
    print_error "Git not found. Install: https://git-scm.com/downloads"
    exit 1
fi

print_success "All prerequisites installed!"

# Check AWS credentials
print_info "Checking AWS credentials..."
if ! aws sts get-caller-identity &>/dev/null; then
    print_error "AWS credentials not configured. Run: aws configure"
    exit 1
fi
print_success "AWS credentials configured!"

# Step 1: Deploy Infrastructure
print_info "Step 1: Deploying Infrastructure with Terraform..."
cd terraform || exit 1

# Create terraform.tfvars if not exists
if [ ! -f terraform.tfvars ]; then
    print_info "Creating terraform.tfvars..."
    cat > terraform.tfvars << 'TFVARS'
aws_region   = "us-east-1"
project_name = "mern-amazona"
cluster_name = "mern-amazona-eks"
environment  = "production"
vpc_cidr     = "10.0.0.0/16"

tags = {
  Project     = "mern-amazona"
  Environment = "production"
  ManagedBy   = "terraform"
}
TFVARS
fi

print_info "Initializing Terraform..."
terraform init

print_info "Planning infrastructure..."
terraform plan -out=tfplan

print_warning "This will create AWS resources (~$141/month cost)"
read -p "Continue with deployment? (yes/no): " confirm
if [ "$confirm" != "yes" ]; then
    print_error "Deployment cancelled"
    exit 0
fi

print_info "Applying Terraform (this takes ~15-20 minutes)..."
terraform apply tfplan

print_success "Infrastructure deployed!"

# Save outputs
terraform output -json > ../terraform-outputs.json

# Get important values
export ECR_REGISTRY=$(terraform output -raw ecr_registry)
export AWS_ACCESS_KEY=$(terraform output -raw gitlab_ci_access_key_id)
export AWS_SECRET_KEY=$(terraform output -raw gitlab_ci_secret_access_key)
export EKS_CLUSTER=$(terraform output -raw cluster_name)

cd ..

# Step 2: Configure kubectl
print_info "Step 2: Configuring kubectl for EKS..."
aws eks update-kubeconfig --region us-east-1 --name "$EKS_CLUSTER"

if kubectl get nodes &>/dev/null; then
    print_success "kubectl configured successfully!"
    kubectl get nodes
else
    print_error "Failed to configure kubectl"
    exit 1
fi

# Step 3: Display GitLab Configuration
echo ""
print_success "Infrastructure deployed successfully!"
echo ""
print_warning "NEXT STEPS - Configure GitLab CI/CD Variables:"
echo ""
echo "Go to: GitLab Project > Settings > CI/CD > Variables"
echo ""
echo "Add these variables (mark as Protected and Masked):"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "AWS_ACCESS_KEY_ID       = $AWS_ACCESS_KEY"
echo "AWS_SECRET_ACCESS_KEY   = $AWS_SECRET_KEY"
echo "AWS_REGION              = us-east-1"
echo "ECR_REGISTRY            = $ECR_REGISTRY"
echo "EKS_CLUSTER_NAME        = $EKS_CLUSTER"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Also add these application secrets:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "MONGODB_URI             = mongodb+srv://user:pass@cluster.mongodb.net/amazona"
echo "JWT_SECRET              = $(openssl rand -base64 32)"
echo "PAYPAL_CLIENT_ID        = your-paypal-client-id"
echo "GOOGLE_API_KEY          = your-google-api-key"
echo "CLOUDINARY_CLOUD_NAME   = your-cloudinary-cloud"
echo "CLOUDINARY_API_KEY      = your-cloudinary-api-key"
echo "CLOUDINARY_API_SECRET   = your-cloudinary-api-secret"
echo "MAILGUN_API_KEY         = your-mailgun-api-key"
echo "MAILGUN_DOMAIN          = your-mailgun-domain"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Step 4: GitLab Setup
print_info "Step 4: GitLab Repository Setup"
echo ""
read -p "Enter your GitLab username: " GITLAB_USER
read -p "Enter your GitLab project name (default: mern-amazona): " GITLAB_PROJECT
GITLAB_PROJECT=${GITLAB_PROJECT:-mern-amazona}

GITLAB_URL="https://gitlab.com/$GITLAB_USER/$GITLAB_PROJECT.git"

print_info "GitLab URL: $GITLAB_URL"

# Check if remote exists
if git remote get-url gitlab &>/dev/null; then
    print_warning "GitLab remote already exists, updating..."
    git remote set-url gitlab "$GITLAB_URL"
else
    print_info "Adding GitLab remote..."
    git remote add gitlab "$GITLAB_URL"
fi

print_success "GitLab remote configured!"

# Step 5: Confirm variables added
echo ""
print_warning "Have you added all the variables to GitLab CI/CD?"
read -p "Press Enter after adding variables to continue..."

# Step 6: Push to GitLab
print_info "Step 5: Pushing code to GitLab..."

git add .
git commit -m "Complete CI/CD setup with separate frontend/backend containers" || true

print_info "Pushing to GitLab (this will trigger the pipeline)..."
if git push gitlab main; then
    print_success "Code pushed successfully!"
else
    print_error "Failed to push to GitLab"
    print_info "You may need to authenticate. Use personal access token if needed."
    exit 1
fi

# Step 7: Monitor deployment
echo ""
print_success "Deployment initiated!"
echo ""
print_info "Pipeline URL: https://gitlab.com/$GITLAB_USER/$GITLAB_PROJECT/-/pipelines"
echo ""
print_info "Pipeline stages:"
echo "  1. BUILD (3-5 min) - Builds backend and frontend images"
echo "  2. SECURITY (1-2 min) - Trivy scans both images"
echo "  3. PUSH (1-2 min) - Pushes to ECR"
echo "  4. DEPLOY (3-5 min) - Deploys to EKS"
echo ""
print_info "Total time: ~8-14 minutes"
echo ""

read -p "Wait for pipeline to complete, then press Enter to verify deployment..."

# Step 8: Verify deployment
print_info "Step 6: Verifying deployment..."

print_info "Checking namespace..."
kubectl get namespace mern-amazona

print_info "Checking pods..."
kubectl get pods -n mern-amazona

print_info "Checking services..."
kubectl get svc -n mern-amazona

print_info "Checking HPA..."
kubectl get hpa -n mern-amazona

# Get application URL
print_info "Getting application URL..."
sleep 5  # Wait for LoadBalancer

APP_URL=$(kubectl get svc frontend-service -n mern-amazona -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' 2>/dev/null)

if [ -z "$APP_URL" ]; then
    print_warning "LoadBalancer URL not ready yet. Wait 2-3 minutes and run:"
    echo "kubectl get svc frontend-service -n mern-amazona"
else
    print_success "Application URL: http://$APP_URL"
    
    # Seed database
    print_info "Seeding database..."
    sleep 10  # Wait for app to be ready
    curl -s "http://$APP_URL/api/seed" || print_warning "Seed failed, try manually: curl http://$APP_URL/api/seed"
fi

# Final summary
echo ""
echo -e "${GREEN}"
cat << "EOF"
╔══════════════════════════════════════════════════════════════╗
║                  ✅ DEPLOYMENT COMPLETE! ✅                  ║
╚══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

print_success "Infrastructure: Deployed"
print_success "EKS Cluster: Running"
print_success "Application: Deployed"
print_success "CI/CD Pipeline: Configured"

echo ""
print_info "Next steps:"
echo "  1. Open: http://$APP_URL"
echo "  2. Seed database: curl http://$APP_URL/api/seed"
echo "  3. Login with admin credentials from seed response"
echo ""
print_info "Useful commands:"
echo "  • View pods: kubectl get pods -n mern-amazona"
echo "  • View logs: kubectl logs -f deployment/backend -n mern-amazona"
echo "  • View services: kubectl get svc -n mern-amazona"
echo "  • Scale: kubectl scale deployment backend -n mern-amazona --replicas=3"
echo ""
print_info "Documentation:"
echo "  • Complete guide: README_TWO_CONTAINERS.md"
echo "  • Commands: DEPLOYMENT_COMMANDS.md"
echo "  • Troubleshooting: TROUBLESHOOTING.md"
echo ""
print_success "Happy deploying! 🚀"
