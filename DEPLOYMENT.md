# MERN Amazona - Complete CI/CD Pipeline with EKS Deployment

## Architecture Overview

- **Infrastructure**: AWS EKS with Spot Instances (t3.small) for cost optimization
- **Container Registry**: AWS ECR with image scanning
- **CI/CD**: GitLab CI/CD with Trivy security scanning
- **Orchestration**: Kubernetes with auto-scaling (HPA)
- **Security**: Non-root containers, image scanning, secrets management

## Cost Optimization Features

1. **Spot Instances**: 70-90% cost savings on compute
2. **Single NAT Gateway**: Reduced networking costs
3. **t3.small instances**: Minimal instance size
4. **Auto-scaling**: Scale down during low traffic
5. **ECR Lifecycle Policy**: Automatic image cleanup

## Prerequisites

- AWS Account with appropriate permissions
- GitLab account (self-hosted or GitLab.com)
- Terraform >= 1.0
- kubectl
- AWS CLI
- Docker

## Step 1: Infrastructure Setup with Terraform

### 1.1 Initialize Terraform Backend

First, create the S3 bucket for Terraform state (one-time setup):

```bash
cd terraform

# Comment out the backend block in main.tf temporarily
# Then run:
terraform init
terraform apply -target=aws_s3_bucket.terraform_state -target=aws_s3_bucket_versioning.terraform_state

# Uncomment the backend block and re-initialize
terraform init -migrate-state
```

### 1.2 Deploy Infrastructure

```bash
# Review the plan
terraform plan

# Apply the infrastructure
terraform apply

# Save outputs for later use
terraform output -json > ../outputs.json
```

### 1.3 Get Important Values

```bash
# Get ECR repository URL
terraform output ecr_repository_url

# Get GitLab CI credentials
terraform output gitlab_ci_access_key_id
terraform output gitlab_ci_secret_access_key

# Configure kubectl
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks
```

## Step 2: GitLab Runner Setup

### 2.1 Install GitLab Runner on EC2 (Optional - for self-hosted)

```bash
# Launch a t3.micro instance (free tier eligible)
# SSH into the instance and run:

curl -L "https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh" | sudo bash
sudo apt-get install gitlab-runner

# Register the runner
sudo gitlab-runner register \
  --url https://gitlab.com/ \
  --registration-token YOUR_TOKEN \
  --executor docker \
  --docker-image docker:24-dind \
  --docker-privileged \
  --tag-list docker
```

### 2.2 Configure GitLab CI/CD Variables

Go to your GitLab project: **Settings > CI/CD > Variables**

Add the following variables (mark as **Protected** and **Masked**):

```
AWS_ACCESS_KEY_ID          = <from terraform output>
AWS_SECRET_ACCESS_KEY      = <from terraform output>
AWS_REGION                 = us-east-1
ECR_REGISTRY              = <from terraform output>
ECR_REPOSITORY            = mern-amazona
EKS_CLUSTER_NAME          = mern-amazona-eks

# Application Secrets
MONGODB_URI               = mongodb+srv://user:pass@cluster.mongodb.net/amazona
JWT_SECRET                = your-super-secret-jwt-key-min-32-chars
PAYPAL_CLIENT_ID          = your-paypal-client-id
GOOGLE_API_KEY            = your-google-api-key
CLOUDINARY_CLOUD_NAME     = your-cloudinary-cloud-name
CLOUDINARY_API_KEY        = your-cloudinary-api-key
CLOUDINARY_API_SECRET     = your-cloudinary-api-secret
MAILGUN_API_KEY           = your-mailgun-api-key
MAILGUN_DOMAIN            = your-mailgun-domain
```

## Step 3: MongoDB Setup (Atlas - Free Tier)

1. Go to [MongoDB Atlas](https://cloud.mongodb.com)
2. Create a free M0 cluster
3. Create a database user
4. Whitelist IP: `0.0.0.0/0` (for EKS access)
5. Get connection string and add to GitLab variables

## Step 4: Deploy Application

### 4.1 Push Code to GitLab

```bash
# Add GitLab remote
git remote add gitlab https://gitlab.com/your-username/mern-amazona.git

# Push to main branch (triggers pipeline)
git push gitlab main
```

### 4.2 Monitor Pipeline

1. Go to **CI/CD > Pipelines** in GitLab
2. Watch the pipeline stages:
   - **Build**: Creates Docker image
   - **Security**: Trivy vulnerability scan
   - **Push**: Pushes to ECR
   - **Deploy**: Deploys to EKS

### 4.3 Verify Deployment

```bash
# Check pods
kubectl get pods -n mern-amazona

# Check service
kubectl get svc -n mern-amazona

# Get LoadBalancer URL
kubectl get svc mern-amazona-service -n mern-amazona -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'

# Check logs
kubectl logs -f deployment/mern-amazona -n mern-amazona
```

## Step 5: Access Application

```bash
# Get the LoadBalancer URL
export APP_URL=$(kubectl get svc mern-amazona-service -n mern-amazona -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

echo "Application URL: http://$APP_URL"

# Seed database (first time only)
curl http://$APP_URL/api/seed
```

## Security Features

### 1. Image Scanning with Trivy
- Scans for vulnerabilities before deployment
- Fails pipeline on CRITICAL vulnerabilities
- Generates security reports

### 2. Container Security
- Non-root user (UID 1001)
- Read-only root filesystem where possible
- Dropped all capabilities
- Security context enforced

### 3. Secrets Management
- Kubernetes secrets for sensitive data
- GitLab CI/CD masked variables
- No secrets in code or images

### 4. Network Security
- Private subnets for EKS nodes
- Security groups with minimal access
- LoadBalancer for controlled ingress

## Monitoring and Maintenance

### View Logs
```bash
kubectl logs -f deployment/mern-amazona -n mern-amazona
```

### Scale Application
```bash
kubectl scale deployment mern-amazona -n mern-amazona --replicas=3
```

### Update Application
```bash
# Just push to main branch
git push gitlab main
```

### Rollback Deployment
```bash
# Use GitLab UI: Go to pipeline and click "Rollback" job
# Or manually:
kubectl rollout undo deployment/mern-amazona -n mern-amazona
```

### Check HPA Status
```bash
kubectl get hpa -n mern-amazona
```

## Cost Estimation (Monthly)

- **EKS Control Plane**: $73
- **EC2 Spot Instances (2x t3.small)**: ~$15-20
- **NAT Gateway**: ~$32
- **LoadBalancer**: ~$16
- **ECR Storage**: ~$1
- **Data Transfer**: ~$5-10

**Total: ~$142-151/month** (can be reduced further with Reserved Instances)

## Troubleshooting

### Pipeline Fails at Security Stage
```bash
# Check Trivy report in GitLab artifacts
# Update base image or fix vulnerabilities
```

### Pods Not Starting
```bash
kubectl describe pod <pod-name> -n mern-amazona
kubectl logs <pod-name> -n mern-amazona
```

### Cannot Connect to MongoDB
```bash
# Verify MongoDB URI in secrets
kubectl get secret app-secrets -n mern-amazona -o yaml
# Check MongoDB Atlas IP whitelist
```

### LoadBalancer Not Getting External IP
```bash
# Check AWS LoadBalancer Controller
kubectl get svc -n mern-amazona
# Wait 2-3 minutes for AWS to provision
```

## Cleanup

To destroy all infrastructure and avoid charges:

```bash
# Delete Kubernetes resources
kubectl delete namespace mern-amazona

# Destroy Terraform infrastructure
cd terraform
terraform destroy

# Delete ECR images manually if needed
aws ecr list-images --repository-name mern-amazona --region us-east-1
```

## CI/CD Pipeline Flow

```
┌─────────────┐
│   Git Push  │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│    Build    │ ──► Docker Image
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Security  │ ──► Trivy Scan (CRITICAL = Fail)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Push ECR   │ ──► AWS ECR
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Deploy EKS  │ ──► Rolling Update
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Production │ ──► Live Application
└─────────────┘
```

## Best Practices Implemented

✅ Multi-stage Docker builds for smaller images
✅ Non-root containers for security
✅ Vulnerability scanning with Trivy
✅ Secrets management with Kubernetes secrets
✅ Auto-scaling with HPA
✅ Rolling updates with zero downtime
✅ Health checks (liveness & readiness probes)
✅ Resource limits and requests
✅ Spot instances for cost optimization
✅ ECR image lifecycle policies
✅ Infrastructure as Code with Terraform
✅ GitOps workflow with GitLab CI/CD

## Support

For issues or questions:
- Check GitLab pipeline logs
- Review Kubernetes events: `kubectl get events -n mern-amazona`
- Check application logs: `kubectl logs -f deployment/mern-amazona -n mern-amazona`

## License

MIT
