# MERN Amazona - Complete CI/CD with Separate Frontend & Backend

## 🏗️ Architecture Overview

This project deploys a **MERN stack application** with **separate frontend and backend containers** to AWS EKS using GitLab CI/CD and Terraform.

### Two-Container Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     AWS EKS Cluster                          │
│                                                              │
│  ┌──────────────────────┐    ┌──────────────────────┐      │
│  │   Frontend Pods      │    │   Backend Pods       │      │
│  │   (Nginx + React)    │───▶│   (Node.js + API)    │      │
│  │   Port: 8080         │    │   Port: 4000         │      │
│  │   Replicas: 2-5      │    │   Replicas: 2-5      │      │
│  └──────────┬───────────┘    └──────────┬───────────┘      │
│             │                           │                   │
│  ┌──────────▼───────────┐    ┌──────────▼───────────┐      │
│  │  Frontend Service    │    │  Backend Service     │      │
│  │  (LoadBalancer)      │    │  (ClusterIP)         │      │
│  │  Port: 80→8080       │    │  Port: 4000          │      │
│  └──────────────────────┘    └──────────────────────┘      │
│             │                                                │
└─────────────┼────────────────────────────────────────────────┘
              │
              ▼
         Internet Users
```

## 📦 What's Included

### 1. Separate Dockerfiles
- **backend/Dockerfile** - Optimized Node.js API (Alpine, non-root, health checks)
- **frontend/Dockerfile** - Optimized React + Nginx (Alpine, non-root, health checks)

### 2. Terraform Infrastructure
- VPC with public/private subnets
- EKS cluster with spot instances (t3.small)
- 2 ECR repositories (frontend + backend)
- IAM roles and policies
- Cost-optimized setup (~$141/month)

### 3. Kubernetes Manifests
- **backend-deployment.yaml** - Backend pods, service, HPA
- **frontend-deployment.yaml** - Frontend pods, service, HPA
- Separate auto-scaling for each tier
- Network policies and resource quotas

### 4. GitLab CI/CD Pipeline
- Builds both images in parallel
- Trivy security scanning for both
- Pushes to separate ECR repositories
- Deploys both to EKS with rolling updates

## 🚀 Quick Start

### Step 1: Deploy Infrastructure
```bash
cd terraform
terraform init
terraform apply
```

### Step 2: Configure GitLab Variables
Add these to GitLab CI/CD Variables:

```bash
# AWS (from Terraform outputs)
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
AWS_REGION=us-east-1
ECR_REGISTRY=<account>.dkr.ecr.us-east-1.amazonaws.com
EKS_CLUSTER_NAME=mern-amazona-eks

# Application Secrets
MONGODB_URI=mongodb+srv://...
JWT_SECRET=<generate with: openssl rand -base64 32>
PAYPAL_CLIENT_ID=...
GOOGLE_API_KEY=...
CLOUDINARY_CLOUD_NAME=...
CLOUDINARY_API_KEY=...
CLOUDINARY_API_SECRET=...
MAILGUN_API_KEY=...
MAILGUN_DOMAIN=...
```

### Step 3: Push to GitLab
```bash
git remote add gitlab https://gitlab.com/username/mern-amazona.git
git push gitlab main
```

### Step 4: Verify Deployment
```bash
kubectl get pods -n mern-amazona
kubectl get svc -n mern-amazona

# Get frontend URL
kubectl get svc frontend-service -n mern-amazona
```

## 📁 Project Structure

```
mern-amazona/
├── backend/
│   ├── Dockerfile              # Optimized Node.js backend
│   ├── models/
│   ├── routes/
│   ├── server.js
│   └── package.json
│
├── frontend/
│   ├── Dockerfile              # Optimized React + Nginx
│   ├── nginx.conf              # Custom Nginx config
│   ├── src/
│   ├── public/
│   └── package.json
│
├── terraform/
│   ├── main.tf                 # Infrastructure (VPC, EKS, ECR)
│   ├── variables.tf
│   └── outputs.tf
│
├── k8s/
│   ├── namespace.yaml
│   ├── secret.yaml
│   ├── backend-deployment.yaml  # Backend pods + service + HPA
│   ├── frontend-deployment.yaml # Frontend pods + service + HPA
│   ├── network-policy.yaml
│   └── resource-quota.yaml
│
├── .gitlab-ci.yml              # Complete CI/CD pipeline
└── Documentation files...
```

## 🔄 CI/CD Pipeline Flow

```
Developer Push
      ↓
┌─────────────────────────────────────┐
│  BUILD STAGE (Parallel)             │
│  ├─ Build Backend Image             │
│  └─ Build Frontend Image            │
└─────────────────────────────────────┘
      ↓
┌─────────────────────────────────────┐
│  SECURITY STAGE (Parallel)          │
│  ├─ Trivy Scan Backend              │
│  └─ Trivy Scan Frontend             │
└─────────────────────────────────────┘
      ↓
┌─────────────────────────────────────┐
│  PUSH STAGE (Parallel)              │
│  ├─ Push Backend to ECR             │
│  └─ Push Frontend to ECR            │
└─────────────────────────────────────┘
      ↓
┌─────────────────────────────────────┐
│  DEPLOY STAGE                       │
│  ├─ Deploy Backend to EKS           │
│  ├─ Deploy Frontend to EKS          │
│  └─ Rolling Update (Zero Downtime)  │
└─────────────────────────────────────┘
```

## 🔒 Security Features

### Container Security
- ✅ Non-root users (UID 1001)
- ✅ Alpine base images (minimal attack surface)
- ✅ Multi-stage builds (no build tools in production)
- ✅ Read-only root filesystem (frontend)
- ✅ Dropped all capabilities

### Image Security
- ✅ Trivy vulnerability scanning
- ✅ Pipeline fails on CRITICAL CVEs
- ✅ ECR automatic scanning
- ✅ Separate security reports

### Network Security
- ✅ Backend not exposed to internet (ClusterIP)
- ✅ Frontend communicates with backend internally
- ✅ Network policies for pod isolation
- ✅ Private subnets for EKS nodes

## 💰 Cost Breakdown

| Component | Configuration | Monthly Cost |
|-----------|--------------|--------------|
| EKS Control Plane | 1 cluster | $73.00 |
| EC2 Spot Instances | 2x t3.small | $15-20 |
| NAT Gateway | 1 gateway | $32.00 |
| LoadBalancer | 1 ALB | $16.00 |
| ECR Storage | 2 repos, ~10GB | $1.00 |
| Data Transfer | ~50GB | $5.00 |
| **TOTAL** | | **~$142-147/month** |

## 🎯 Key Features

### 1. Separate Scaling
- Frontend and backend scale independently
- Frontend: 2-5 replicas based on traffic
- Backend: 2-5 replicas based on CPU/memory

### 2. Optimized Images
- **Backend**: 150MB (Alpine + Node.js)
- **Frontend**: 25MB (Nginx + static files)

### 3. Health Checks
- **Backend**: `/api/products` endpoint
- **Frontend**: `/health` endpoint
- Automatic pod restart on failure

### 4. Zero Downtime
- Rolling updates with health checks
- Max surge: 1, Max unavailable: 0
- Automatic rollback on failure

## 📊 Resource Allocation

### Backend Pods
```yaml
Resources:
  Requests: 256Mi RAM, 250m CPU
  Limits: 512Mi RAM, 500m CPU
Replicas: 2-5 (auto-scaling)
```

### Frontend Pods
```yaml
Resources:
  Requests: 128Mi RAM, 100m CPU
  Limits: 256Mi RAM, 200m CPU
Replicas: 2-5 (auto-scaling)
```

## 🔧 Common Operations

### Deploy New Version
```bash
git commit -am "New feature"
git push gitlab main
# Automatic deployment!
```

### Scale Manually
```bash
# Scale backend
kubectl scale deployment backend -n mern-amazona --replicas=3

# Scale frontend
kubectl scale deployment frontend -n mern-amazona --replicas=3
```

### View Logs
```bash
# Backend logs
kubectl logs -f deployment/backend -n mern-amazona

# Frontend logs
kubectl logs -f deployment/frontend -n mern-amazona
```

### Check Status
```bash
kubectl get all -n mern-amazona
kubectl get hpa -n mern-amazona
```

### Rollback
```bash
# Rollback backend
kubectl rollout undo deployment/backend -n mern-amazona

# Rollback frontend
kubectl rollout undo deployment/frontend -n mern-amazona
```

## 🌐 Service Communication

### Frontend → Backend
```javascript
// Frontend makes API calls to backend service
const API_URL = process.env.REACT_APP_API_URL || 'http://backend-service:4000';

// Example API call
fetch(`${API_URL}/api/products`)
  .then(res => res.json())
  .then(data => console.log(data));
```

### Backend → MongoDB
```javascript
// Backend connects to MongoDB Atlas
mongoose.connect(process.env.MONGODB_URI);
```

## 📈 Monitoring

### Check Pod Health
```bash
kubectl get pods -n mern-amazona
kubectl describe pod <pod-name> -n mern-amazona
```

### Check Auto-Scaling
```bash
kubectl get hpa -n mern-amazona
kubectl describe hpa backend-hpa -n mern-amazona
kubectl describe hpa frontend-hpa -n mern-amazona
```

### Check Resource Usage
```bash
kubectl top pods -n mern-amazona
kubectl top nodes
```

## 🆘 Troubleshooting

### Frontend Can't Reach Backend
```bash
# Check backend service
kubectl get svc backend-service -n mern-amazona

# Test from frontend pod
kubectl exec -it <frontend-pod> -n mern-amazona -- wget -O- http://backend-service:4000/api/products
```

### Pods Not Starting
```bash
# Check events
kubectl get events -n mern-amazona --sort-by='.lastTimestamp'

# Check pod details
kubectl describe pod <pod-name> -n mern-amazona

# Check logs
kubectl logs <pod-name> -n mern-amazona
```

### Image Pull Errors
```bash
# Verify ECR repositories exist
aws ecr describe-repositories --region us-east-1

# Check image tags
aws ecr list-images --repository-name mern-amazona-backend --region us-east-1
aws ecr list-images --repository-name mern-amazona-frontend --region us-east-1
```

## 📚 Documentation

- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Complete deployment guide
- **[SETUP_CHECKLIST.md](SETUP_CHECKLIST.md)** - Step-by-step checklist
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Command cheat sheet
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - Problem solving
- **[COST_OPTIMIZATION.md](COST_OPTIMIZATION.md)** - Cost reduction
- **[ARCHITECTURE.md](ARCHITECTURE.md)** - Visual diagrams

## ✅ Success Criteria

After deployment, you should have:

- ✅ 2 ECR repositories (frontend + backend)
- ✅ Backend pods running (2 replicas)
- ✅ Frontend pods running (2 replicas)
- ✅ Backend service (ClusterIP)
- ✅ Frontend service (LoadBalancer with external IP)
- ✅ Auto-scaling configured for both
- ✅ Health checks working
- ✅ Zero-downtime deployments
- ✅ Security scanning enabled

## 🎉 Benefits of Two-Container Architecture

### Scalability
- Scale frontend and backend independently
- Frontend can handle more traffic without scaling backend
- Backend can scale based on database load

### Security
- Backend not exposed to internet
- Frontend acts as reverse proxy
- Separate security policies per tier

### Maintenance
- Update frontend without touching backend
- Update backend without frontend downtime
- Separate rollback capability

### Cost Optimization
- Frontend uses less resources (static files)
- Backend scales only when needed
- Efficient resource utilization

## 🚀 Next Steps

1. **Custom Domain**: Add Route53 and SSL/TLS
2. **CDN**: Add CloudFront for frontend static assets
3. **Caching**: Add Redis for backend caching
4. **Monitoring**: Add Prometheus + Grafana
5. **Logging**: Centralize logs with ELK stack

---

**Ready to deploy? Follow [SETUP_CHECKLIST.md](SETUP_CHECKLIST.md)!**
