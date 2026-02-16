# 🚀 QUICK START - Deploy in 3 Commands

## Prerequisites

```bash
# Install required tools
# - AWS CLI: https://aws.amazon.com/cli/
# - Terraform: https://www.terraform.io/downloads
# - kubectl: https://kubernetes.io/docs/tasks/tools/
# - Git: https://git-scm.com/downloads

# Configure AWS
aws configure
```

## Deploy Everything

### Option 1: Automated Script (Recommended)

```bash
cd /home/muhammad/circle-ci-project/mern-amazona
./deploy.sh
```

The script will:
1. ✅ Deploy infrastructure with Terraform
2. ✅ Configure kubectl for EKS
3. ✅ Show you GitLab variables to add
4. ✅ Push code to GitLab
5. ✅ Verify deployment

### Option 2: Manual Commands

```bash
# 1. Deploy Infrastructure
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
terraform init
terraform apply -auto-approve

# 2. Configure kubectl
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks

# 3. Add GitLab Variables
# Go to: GitLab > Settings > CI/CD > Variables
# Add AWS credentials and app secrets (see DEPLOYMENT_COMMANDS.md)

# 4. Push to GitLab
cd /home/muhammad/circle-ci-project/mern-amazona
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git
git add .
git commit -m "Initial deployment"
git push gitlab main

# 5. Wait for pipeline to complete (~8-14 minutes)

# 6. Get application URL
kubectl get svc frontend-service -n mern-amazona

# 7. Seed database
curl http://YOUR_APP_URL/api/seed
```

## What Gets Deployed

```
✅ AWS Infrastructure (Terraform)
   ├─ VPC with subnets
   ├─ EKS cluster (2x t3.small spot instances)
   ├─ 2 ECR repositories (frontend + backend)
   └─ IAM roles and policies

✅ Kubernetes Resources
   ├─ Backend: 2-5 pods (Node.js API)
   ├─ Frontend: 2-5 pods (React + Nginx)
   ├─ Auto-scaling (HPA)
   └─ LoadBalancer service

✅ CI/CD Pipeline (GitLab)
   ├─ Build both images
   ├─ Security scanning (Trivy)
   ├─ Push to ECR
   └─ Deploy to EKS
```

## Verify Deployment

```bash
# Check everything is running
kubectl get all -n mern-amazona

# Get application URL
kubectl get svc frontend-service -n mern-amazona

# Test application
curl http://YOUR_APP_URL/api/products
```

## Common Commands

```bash
# View logs
kubectl logs -f deployment/backend -n mern-amazona
kubectl logs -f deployment/frontend -n mern-amazona

# Scale
kubectl scale deployment backend -n mern-amazona --replicas=3

# Rollback
kubectl rollout undo deployment/backend -n mern-amazona

# Delete everything
kubectl delete namespace mern-amazona
cd terraform && terraform destroy
```

## Cost

**~$141-147/month**
- EKS: $73
- EC2 Spot: $15-20
- NAT Gateway: $32
- LoadBalancer: $16
- ECR + Data: $6

## Documentation

- **[DEPLOYMENT_COMMANDS.md](DEPLOYMENT_COMMANDS.md)** - Complete command reference
- **[README_TWO_CONTAINERS.md](README_TWO_CONTAINERS.md)** - Architecture overview
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - Problem solving
- **[FINAL_SUMMARY.md](FINAL_SUMMARY.md)** - Complete summary

## Support

Issues? Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md) or review pipeline logs in GitLab.

---

**Ready? Run: `./deploy.sh`**
