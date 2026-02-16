# Complete Deployment Commands

## Prerequisites

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install git awscli -y
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
aws configure
```

## 1. Push to GitLab

```bash
cd /home/muhammad/circle-ci-project/mern-amazona
git init
git add .
git commit -m "Initial deployment setup"
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git
git push -u gitlab main
```

## 2. Configure GitLab CI/CD Variables

Go to: **GitLab Project → Settings → CI/CD → Variables**

Add these variables:

```
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
AWS_REGION=us-east-1
ECR_REGISTRY
EKS_CLUSTER_NAME=mern-amazona-eks
MONGODB_URI
JWT_SECRET
PAYPAL_CLIENT_ID
GOOGLE_API_KEY
CLOUDINARY_CLOUD_NAME
CLOUDINARY_API_KEY
CLOUDINARY_API_SECRET
MAILGUN_API_KEY
MAILGUN_DOMAIN
```

## 3. Deploy Infrastructure (Minimal Cost: $0.45/3hrs)

```bash
cd /home/muhammad/circle-ci-project/mern-amazona
./setup-minimal-cost.sh
cd terraform
terraform init
terraform apply -auto-approve
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks
```

## 4. Verify Deployment

```bash
kubectl get pods -n mern-amazona
kubectl get svc -n mern-amazona
```

## 5. Get Application URL

```bash
kubectl get svc frontend-service -n mern-amazona -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

## 6. Cleanup (After 3 Hours)

```bash
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
terraform destroy -auto-approve
```

## Alternative: Production Setup ($141/month)

```bash
cd /home/muhammad/circle-ci-project/mern-amazona
./deploy.sh
```

## Common Operations

```bash
# View logs
kubectl logs -f deployment/backend -n mern-amazona
kubectl logs -f deployment/frontend -n mern-amazona

# Scale
kubectl scale deployment backend -n mern-amazona --replicas=3

# Rollback
kubectl rollout undo deployment/backend -n mern-amazona

# View all resources
kubectl get all -n mern-amazona
```

## Automated Scripts

```bash
# Push to Git
./push-to-git.sh

# Setup minimal cost
./setup-minimal-cost.sh

# Full deployment
./deploy.sh
```
