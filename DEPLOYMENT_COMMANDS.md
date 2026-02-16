# 🚀 COMPLETE DEPLOYMENT COMMANDS

## Prerequisites Check

```bash
# Check all required tools are installed
aws --version          # AWS CLI
terraform --version    # Terraform
kubectl version --client  # kubectl
docker --version       # Docker
git --version         # Git

# Configure AWS CLI
aws configure
# Enter:
# - AWS Access Key ID
# - AWS Secret Access Key
# - Default region: us-east-1
# - Default output format: json

# Verify AWS credentials
aws sts get-caller-identity
```

---

## STEP 1: Deploy Infrastructure with Terraform

```bash
# Navigate to project directory
cd /home/muhammad/circle-ci-project/mern-amazona

# Navigate to terraform directory
cd terraform

# Create terraform.tfvars file
cat > terraform.tfvars << 'EOF'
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
EOF

# Initialize Terraform (first time only)
terraform init

# Review what will be created
terraform plan

# Deploy infrastructure (takes ~15-20 minutes)
terraform apply -auto-approve

# Save outputs to file
terraform output -json > ../terraform-outputs.json

# Display important outputs
echo "=== ECR Registry ==="
terraform output ecr_registry

echo "=== ECR Backend Repository ==="
terraform output ecr_backend_repository_url

echo "=== ECR Frontend Repository ==="
terraform output ecr_frontend_repository_url

echo "=== GitLab CI Access Key ==="
terraform output gitlab_ci_access_key_id

echo "=== GitLab CI Secret Key ==="
terraform output -raw gitlab_ci_secret_access_key

echo "=== EKS Cluster Name ==="
terraform output cluster_name

# Configure kubectl to access EKS cluster
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks

# Verify cluster access
kubectl get nodes
kubectl cluster-info
```

---

## STEP 2: Setup MongoDB Atlas (Free Tier)

```bash
# 1. Go to https://cloud.mongodb.com
# 2. Sign up / Login
# 3. Create a new cluster (M0 Free tier)
# 4. Create database user:
#    - Username: admin
#    - Password: <generate strong password>
# 5. Network Access: Add IP Address
#    - Add: 0.0.0.0/0 (Allow access from anywhere)
# 6. Get connection string:
#    - Click "Connect" > "Connect your application"
#    - Copy connection string
#    - Replace <password> with your password
#    - Example: mongodb+srv://admin:password@cluster0.xxxxx.mongodb.net/amazona

# Save MongoDB URI for later
export MONGODB_URI="mongodb+srv://admin:YOUR_PASSWORD@cluster0.xxxxx.mongodb.net/amazona"
echo $MONGODB_URI
```

---

## STEP 3: Generate Application Secrets

```bash
# Generate JWT Secret
export JWT_SECRET=$(openssl rand -base64 32)
echo "JWT_SECRET: $JWT_SECRET"

# For other services, sign up and get API keys:
# - PayPal: https://developer.paypal.com
# - Google Maps: https://console.cloud.google.com
# - Cloudinary: https://cloudinary.com
# - Mailgun: https://www.mailgun.com

# Example values (replace with your actual keys)
export PAYPAL_CLIENT_ID="your-paypal-client-id"
export GOOGLE_API_KEY="your-google-api-key"
export CLOUDINARY_CLOUD_NAME="your-cloudinary-cloud"
export CLOUDINARY_API_KEY="your-cloudinary-api-key"
export CLOUDINARY_API_SECRET="your-cloudinary-api-secret"
export MAILGUN_API_KEY="your-mailgun-api-key"
export MAILGUN_DOMAIN="your-mailgun-domain"
```

---

## STEP 4: Create GitLab Repository

```bash
# Go to GitLab (https://gitlab.com)
# 1. Click "New Project"
# 2. Project name: mern-amazona
# 3. Visibility: Private
# 4. Click "Create project"

# Get your GitLab repository URL
# Example: https://gitlab.com/YOUR_USERNAME/mern-amazona.git

# Add GitLab remote to your local repository
cd /home/muhammad/circle-ci-project/mern-amazona
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git

# Verify remote
git remote -v
```

---

## STEP 5: Configure GitLab CI/CD Variables

```bash
# Go to GitLab project: Settings > CI/CD > Variables

# Add the following variables (click "Add variable" for each):

# AWS Configuration (from Terraform outputs)
cd /home/muhammad/circle-ci-project/mern-amazona/terraform

# Get values
export AWS_ACCESS_KEY_ID=$(terraform output -raw gitlab_ci_access_key_id)
export AWS_SECRET_ACCESS_KEY=$(terraform output -raw gitlab_ci_secret_access_key)
export ECR_REGISTRY=$(terraform output -raw ecr_registry)
export EKS_CLUSTER_NAME=$(terraform output -raw cluster_name)

echo "=== Copy these values to GitLab CI/CD Variables ==="
echo ""
echo "AWS_ACCESS_KEY_ID: $AWS_ACCESS_KEY_ID"
echo "AWS_SECRET_ACCESS_KEY: $AWS_SECRET_ACCESS_KEY"
echo "AWS_REGION: us-east-1"
echo "ECR_REGISTRY: $ECR_REGISTRY"
echo "EKS_CLUSTER_NAME: $EKS_CLUSTER_NAME"
echo ""
echo "MONGODB_URI: $MONGODB_URI"
echo "JWT_SECRET: $JWT_SECRET"
echo "PAYPAL_CLIENT_ID: $PAYPAL_CLIENT_ID"
echo "GOOGLE_API_KEY: $GOOGLE_API_KEY"
echo "CLOUDINARY_CLOUD_NAME: $CLOUDINARY_CLOUD_NAME"
echo "CLOUDINARY_API_KEY: $CLOUDINARY_API_KEY"
echo "CLOUDINARY_API_SECRET: $CLOUDINARY_API_SECRET"
echo "MAILGUN_API_KEY: $MAILGUN_API_KEY"
echo "MAILGUN_DOMAIN: $MAILGUN_DOMAIN"
```

### Add Variables in GitLab UI:

1. Go to: **GitLab Project > Settings > CI/CD > Variables > Expand**
2. Click **"Add variable"** for each:

| Key | Value | Protected | Masked |
|-----|-------|-----------|--------|
| AWS_ACCESS_KEY_ID | (from above) | ✓ | ✓ |
| AWS_SECRET_ACCESS_KEY | (from above) | ✓ | ✓ |
| AWS_REGION | us-east-1 | ✓ | ✗ |
| ECR_REGISTRY | (from above) | ✓ | ✗ |
| EKS_CLUSTER_NAME | mern-amazona-eks | ✓ | ✗ |
| MONGODB_URI | (from above) | ✓ | ✓ |
| JWT_SECRET | (from above) | ✓ | ✓ |
| PAYPAL_CLIENT_ID | (your value) | ✓ | ✓ |
| GOOGLE_API_KEY | (your value) | ✓ | ✓ |
| CLOUDINARY_CLOUD_NAME | (your value) | ✓ | ✗ |
| CLOUDINARY_API_KEY | (your value) | ✓ | ✓ |
| CLOUDINARY_API_SECRET | (your value) | ✓ | ✓ |
| MAILGUN_API_KEY | (your value) | ✓ | ✓ |
| MAILGUN_DOMAIN | (your value) | ✓ | ✗ |

---

## STEP 6: Setup GitLab Runner (Self-Hosted)

### Option A: Use GitLab.com Shared Runners (Easiest)

```bash
# Go to: GitLab Project > Settings > CI/CD > Runners
# Enable "Shared runners" toggle
# No additional setup needed!
```

### Option B: Setup Self-Hosted Runner (On EC2)

```bash
# Launch EC2 instance (t3.small, Ubuntu 22.04)
# SSH into the instance

# Install GitLab Runner
curl -L "https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh" | sudo bash
sudo apt-get install gitlab-runner

# Install Docker
sudo apt-get update
sudo apt-get install -y docker.io
sudo usermod -aG docker gitlab-runner
sudo systemctl enable docker
sudo systemctl start docker

# Get registration token from GitLab
# Go to: Settings > CI/CD > Runners > Expand > Copy registration token

# Register runner
sudo gitlab-runner register \
  --non-interactive \
  --url "https://gitlab.com/" \
  --registration-token "YOUR_REGISTRATION_TOKEN" \
  --executor "docker" \
  --docker-image "docker:24-dind" \
  --description "mern-amazona-runner" \
  --tag-list "docker" \
  --docker-privileged \
  --docker-volumes "/var/run/docker.sock:/var/run/docker.sock"

# Verify runner
sudo gitlab-runner verify
sudo gitlab-runner list

# Start runner
sudo gitlab-runner start
```

---

## STEP 7: Push Code to GitLab (Trigger Pipeline)

```bash
# Navigate to project directory
cd /home/muhammad/circle-ci-project/mern-amazona

# Check current status
git status

# Add all files
git add .

# Commit changes
git commit -m "Initial commit: Complete CI/CD setup with separate frontend/backend"

# Push to GitLab (this will trigger the pipeline)
git push gitlab main

# If you get authentication error, use personal access token:
# 1. GitLab > Settings > Access Tokens
# 2. Create token with 'api' and 'write_repository' scopes
# 3. Use token as password when pushing
```

---

## STEP 8: Monitor Pipeline Execution

```bash
# Go to GitLab: CI/CD > Pipelines
# You should see a running pipeline

# Pipeline stages:
# 1. BUILD (3-5 min) - Builds backend and frontend images
# 2. SECURITY (1-2 min) - Trivy scans both images
# 3. PUSH (1-2 min) - Pushes to ECR
# 4. DEPLOY (3-5 min) - Deploys to EKS

# Total time: ~8-14 minutes

# Watch pipeline in terminal (optional)
# Install GitLab CLI first: https://gitlab.com/gitlab-org/cli
# glab ci view
```

---

## STEP 9: Verify Deployment on EKS

```bash
# Wait for pipeline to complete, then verify:

# Check namespace
kubectl get namespace mern-amazona

# Check all resources
kubectl get all -n mern-amazona

# Check pods (should see 2 backend + 2 frontend pods)
kubectl get pods -n mern-amazona

# Check services
kubectl get svc -n mern-amazona

# Check HPA (auto-scaling)
kubectl get hpa -n mern-amazona

# Check secrets
kubectl get secrets -n mern-amazona

# View pod details
kubectl describe pod -n mern-amazona

# Check pod logs
kubectl logs -f deployment/backend -n mern-amazona
kubectl logs -f deployment/frontend -n mern-amazona
```

---

## STEP 10: Get Application URL

```bash
# Get LoadBalancer URL (frontend)
kubectl get svc frontend-service -n mern-amazona

# Wait for EXTERNAL-IP (may take 2-3 minutes)
# Output example:
# NAME               TYPE           CLUSTER-IP      EXTERNAL-IP                                                              PORT(S)        AGE
# frontend-service   LoadBalancer   10.100.123.45   a1b2c3d4e5f6g7h8-1234567890.us-east-1.elb.amazonaws.com   80:31234/TCP   5m

# Get the URL
export APP_URL=$(kubectl get svc frontend-service -n mern-amazona -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
echo "Application URL: http://$APP_URL"

# Test backend service (internal)
kubectl run test-pod --rm -it --image=busybox --restart=Never -- wget -O- http://backend-service.mern-amazona.svc.cluster.local:4000/api/products
```

---

## STEP 11: Seed Database (First Time Only)

```bash
# Seed initial data (admin user + sample products)
curl http://$APP_URL/api/seed

# Expected output:
# {
#   "message": "Data seeded successfully",
#   "admin": {
#     "email": "admin@example.com",
#     "password": "123456"
#   },
#   "products": 6
# }

# Save admin credentials for login
```

---

## STEP 12: Test Application

```bash
# Open in browser
echo "Open this URL in your browser: http://$APP_URL"

# Or use curl to test
curl http://$APP_URL
curl http://$APP_URL/api/products

# Test endpoints
curl http://$APP_URL/api/products | jq
curl http://$APP_URL/api/users/signin -X POST \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"123456"}' | jq
```

---

## STEP 13: Monitor Application

```bash
# Watch pods
kubectl get pods -n mern-amazona -w

# Watch HPA (auto-scaling)
kubectl get hpa -n mern-amazona -w

# Check resource usage
kubectl top pods -n mern-amazona
kubectl top nodes

# View events
kubectl get events -n mern-amazona --sort-by='.lastTimestamp'

# Stream logs
kubectl logs -f deployment/backend -n mern-amazona --tail=100
kubectl logs -f deployment/frontend -n mern-amazona --tail=100
```

---

## STEP 14: Make Changes and Redeploy

```bash
# Make changes to your code
cd /home/muhammad/circle-ci-project/mern-amazona

# Example: Update backend
echo "// Updated" >> backend/server.js

# Commit and push
git add .
git commit -m "Update backend"
git push gitlab main

# Pipeline will automatically:
# 1. Build new images
# 2. Scan for vulnerabilities
# 3. Push to ECR
# 4. Deploy to EKS with zero downtime

# Monitor deployment
kubectl rollout status deployment/backend -n mern-amazona
kubectl rollout status deployment/frontend -n mern-amazona
```

---

## TROUBLESHOOTING COMMANDS

### If Pipeline Fails

```bash
# Check GitLab pipeline logs in UI
# Or check runner logs (if self-hosted)
sudo journalctl -u gitlab-runner -f
```

### If Pods Don't Start

```bash
# Check pod status
kubectl get pods -n mern-amazona

# Describe pod
kubectl describe pod <pod-name> -n mern-amazona

# Check logs
kubectl logs <pod-name> -n mern-amazona

# Check events
kubectl get events -n mern-amazona --sort-by='.lastTimestamp'

# Common issues:
# 1. ImagePullBackOff - Check ECR permissions
# 2. CrashLoopBackOff - Check logs for errors
# 3. Pending - Check node resources
```

### If LoadBalancer Pending

```bash
# Check service
kubectl describe svc frontend-service -n mern-amazona

# Check AWS LoadBalancer
aws elbv2 describe-load-balancers --region us-east-1

# Wait 2-3 minutes for AWS to provision
kubectl get svc frontend-service -n mern-amazona -w
```

### If Can't Connect to MongoDB

```bash
# Test MongoDB connection from pod
kubectl run mongodb-test --rm -it --image=mongo:6 --restart=Never -- \
  mongosh "$MONGODB_URI"

# Check MongoDB Atlas:
# 1. Network Access: 0.0.0.0/0 allowed
# 2. Database user exists
# 3. Connection string is correct
```

---

## ROLLBACK COMMANDS

```bash
# Rollback backend
kubectl rollout undo deployment/backend -n mern-amazona
kubectl rollout status deployment/backend -n mern-amazona

# Rollback frontend
kubectl rollout undo deployment/frontend -n mern-amazona
kubectl rollout status deployment/frontend -n mern-amazona

# Rollback to specific revision
kubectl rollout history deployment/backend -n mern-amazona
kubectl rollout undo deployment/backend -n mern-amazona --to-revision=2

# Or use GitLab pipeline rollback job (manual trigger)
```

---

## CLEANUP COMMANDS (When Done)

```bash
# Delete Kubernetes resources
kubectl delete namespace mern-amazona

# Destroy Terraform infrastructure
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
terraform destroy -auto-approve

# Delete ECR images (optional)
aws ecr batch-delete-image \
  --repository-name mern-amazona-backend \
  --image-ids imageTag=latest \
  --region us-east-1

aws ecr batch-delete-image \
  --repository-name mern-amazona-frontend \
  --image-ids imageTag=latest \
  --region us-east-1

# Remove GitLab remote
cd /home/muhammad/circle-ci-project/mern-amazona
git remote remove gitlab
```

---

## COMPLETE DEPLOYMENT SCRIPT (All-in-One)

```bash
#!/bin/bash
set -e

echo "🚀 Starting Complete Deployment..."

# Step 1: Deploy Infrastructure
echo "📦 Step 1: Deploying Infrastructure..."
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
terraform init
terraform apply -auto-approve
terraform output -json > ../terraform-outputs.json

# Step 2: Configure kubectl
echo "☸️ Step 2: Configuring kubectl..."
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks
kubectl get nodes

# Step 3: Get outputs
echo "📋 Step 3: Getting Terraform outputs..."
export ECR_REGISTRY=$(terraform output -raw ecr_registry)
export AWS_KEY=$(terraform output -raw gitlab_ci_access_key_id)
export AWS_SECRET=$(terraform output -raw gitlab_ci_secret_access_key)

echo ""
echo "=== IMPORTANT: Add these to GitLab CI/CD Variables ==="
echo "AWS_ACCESS_KEY_ID: $AWS_KEY"
echo "AWS_SECRET_ACCESS_KEY: $AWS_SECRET"
echo "ECR_REGISTRY: $ECR_REGISTRY"
echo ""
echo "Also add: MONGODB_URI, JWT_SECRET, and other API keys"
echo ""
read -p "Press Enter after adding variables to GitLab..."

# Step 4: Push to GitLab
echo "🔄 Step 4: Pushing to GitLab..."
cd /home/muhammad/circle-ci-project/mern-amazona
git add .
git commit -m "Complete CI/CD setup" || true
git push gitlab main

echo ""
echo "✅ Deployment initiated!"
echo "📊 Monitor pipeline at: https://gitlab.com/YOUR_USERNAME/mern-amazona/-/pipelines"
echo ""
echo "After pipeline completes, run:"
echo "kubectl get svc frontend-service -n mern-amazona"
echo ""
```

---

## VERIFICATION CHECKLIST

After deployment, verify:

```bash
# ✅ Infrastructure
terraform output

# ✅ EKS Cluster
kubectl get nodes

# ✅ Namespaces
kubectl get namespace mern-amazona

# ✅ Pods Running
kubectl get pods -n mern-amazona | grep Running

# ✅ Services
kubectl get svc -n mern-amazona

# ✅ HPA Configured
kubectl get hpa -n mern-amazona

# ✅ Application Accessible
curl http://$APP_URL/api/products

# ✅ Database Seeded
curl http://$APP_URL/api/seed

# ✅ All checks passed!
echo "🎉 Deployment successful!"
```

---

## QUICK REFERENCE

```bash
# View all resources
kubectl get all -n mern-amazona

# View logs
kubectl logs -f deployment/backend -n mern-amazona
kubectl logs -f deployment/frontend -n mern-amazona

# Scale manually
kubectl scale deployment backend -n mern-amazona --replicas=3

# Restart deployment
kubectl rollout restart deployment/backend -n mern-amazona

# Get application URL
kubectl get svc frontend-service -n mern-amazona

# Check pipeline
# Go to: https://gitlab.com/YOUR_USERNAME/mern-amazona/-/pipelines
```

---

**🎉 Deployment Complete! Your application is now running on AWS EKS with full CI/CD automation!**
