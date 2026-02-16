# MERN Amazona - AWS EKS Deployment

Complete CI/CD pipeline with GitLab, Terraform, and Kubernetes.

## Quick Start

```bash
cd /home/muhammad/circle-ci-project/mern-amazona
./run.sh
```

## Manual Deployment

### 1. Push to GitLab
```bash
git init
git add .
git commit -m "Initial deployment"
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git
git push -u gitlab main
```

### 2. Configure GitLab Variables
Go to: **Settings → CI/CD → Variables**

Required variables:
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_REGION`
- `ECR_REGISTRY`
- `EKS_CLUSTER_NAME`
- `MONGODB_URI`
- `JWT_SECRET`
- API keys (PayPal, Google, Cloudinary, Mailgun)

### 3. Deploy Infrastructure

**Minimal Cost ($0.45/3hrs):**
```bash
./setup-minimal-cost.sh
cd terraform && terraform apply
```

**Production ($141/month):**
```bash
cd terraform && terraform apply
```

### 4. Configure kubectl
```bash
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks
```

### 5. Verify
```bash
kubectl get pods -n mern-amazona
kubectl get svc frontend-service -n mern-amazona
```

## Architecture

```
Frontend (React + Nginx) → Backend (Node.js API) → MongoDB Atlas
         ↓                        ↓
    LoadBalancer            ClusterIP
```

## Cost

| Setup | Duration | Cost |
|-------|----------|------|
| Minimal | 3 hours | $0.45 |
| Production | Monthly | $141 |

## Operations

```bash
# View logs
kubectl logs -f deployment/backend -n mern-amazona

# Scale
kubectl scale deployment backend -n mern-amazona --replicas=3

# Rollback
kubectl rollout undo deployment/backend -n mern-amazona

# Destroy
cd terraform && terraform destroy
```

## Documentation

- `COMMANDS.md` - All commands
- `MINIMAL_COST_3HOURS.md` - Cost optimization
- `DEPLOYMENT_COMMANDS.md` - Detailed guide

## Support

Check `TROUBLESHOOTING.md` for common issues.
