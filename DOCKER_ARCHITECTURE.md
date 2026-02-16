# Separate Frontend & Backend Docker Architecture

## Overview

This project uses **separate Docker containers** for frontend and backend:

- **Backend**: Node.js API (Port 4000)
- **Frontend**: React SPA with Nginx (Port 8080)

## Architecture Benefits

✅ **Independent Scaling** - Scale frontend and backend separately
✅ **Faster Builds** - Only rebuild changed component
✅ **Better Security** - Isolated containers with minimal permissions
✅ **Easier Debugging** - Separate logs and metrics
✅ **Optimized Resources** - Different resource limits per component

## Docker Images

### Backend Image
```dockerfile
# Location: backend/Dockerfile
FROM node:18-alpine
- Multi-stage build
- Production dependencies only
- Non-root user (UID 1001)
- Health checks included
- Size: ~150MB
```

### Frontend Image
```dockerfile
# Location: frontend/Dockerfile
FROM nginx:alpine
- Multi-stage build (Node.js → Nginx)
- Static files only in final image
- Custom Nginx config
- Non-root user (UID 1001)
- Size: ~25MB
```

## Local Development

### Build Images Locally

```bash
# Build backend
cd backend
docker build -t mern-amazona-backend:local .

# Build frontend
cd frontend
docker build -t mern-amazona-frontend:local .
```

### Run Locally with Docker Compose

Create `docker-compose.yml`:

```yaml
version: '3.8'

services:
  backend:
    build: ./backend
    ports:
      - "4000:4000"
    environment:
      - MONGODB_URI=${MONGODB_URI}
      - JWT_SECRET=${JWT_SECRET}
      - NODE_ENV=production
    restart: unless-stopped

  frontend:
    build: ./frontend
    ports:
      - "8080:8080"
    environment:
      - REACT_APP_API_URL=http://backend:4000
    depends_on:
      - backend
    restart: unless-stopped
```

Run:
```bash
docker-compose up -d
```

Access:
- Frontend: http://localhost:8080
- Backend API: http://localhost:4000/api

## Kubernetes Deployment

### Architecture

```
┌─────────────────────────────────────────────────┐
│              LoadBalancer (Port 80)              │
└────────────────────┬────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────┐
│         Frontend Service (ClusterIP)            │
│              Port 8080                           │
└────────────────────┬────────────────────────────┘
                     │
        ┌────────────┴────────────┐
        ▼                         ▼
┌──────────────┐          ┌──────────────┐
│  Frontend    │          │  Frontend    │
│  Pod 1       │          │  Pod 2       │
│  (Nginx)     │          │  (Nginx)     │
└──────────────┘          └──────────────┘
        │                         │
        └────────────┬────────────┘
                     │ API Calls
                     ▼
┌─────────────────────────────────────────────────┐
│         Backend Service (ClusterIP)             │
│              Port 4000                           │
└────────────────────┬────────────────────────────┘
                     │
        ┌────────────┴────────────┐
        ▼                         ▼
┌──────────────┐          ┌──────────────┐
│  Backend     │          │  Backend     │
│  Pod 1       │          │  Pod 2       │
│  (Node.js)   │          │  (Node.js)   │
└──────────────┘          └──────────────┘
        │                         │
        └────────────┬────────────┘
                     │
                     ▼
              MongoDB Atlas
```

### Deployments

**Backend Deployment** (`k8s/backend-deployment.yaml`):
- 2-5 replicas (auto-scaling)
- 256Mi-512Mi memory
- 250m-500m CPU
- ClusterIP service (internal only)

**Frontend Deployment** (`k8s/frontend-deployment.yaml`):
- 2-5 replicas (auto-scaling)
- 128Mi-256Mi memory
- 100m-200m CPU
- LoadBalancer service (public access)

## CI/CD Pipeline

### Pipeline Stages

```
┌──────────────────────────────────────────────────┐
│  Stage 1: BUILD (Parallel)                       │
│  ├─ build_backend    (5 min)                     │
│  └─ build_frontend   (3 min)                     │
└──────────────────────────────────────────────────┘
                     │
                     ▼
┌──────────────────────────────────────────────────┐
│  Stage 2: SECURITY (Parallel)                    │
│  ├─ trivy_scan_backend   (2 min)                 │
│  └─ trivy_scan_frontend  (2 min)                 │
└──────────────────────────────────────────────────┘
                     │
                     ▼
┌──────────────────────────────────────────────────┐
│  Stage 3: PUSH (Parallel)                        │
│  ├─ push_backend_to_ecr   (2 min)                │
│  └─ push_frontend_to_ecr  (2 min)                │
└──────────────────────────────────────────────────┘
                     │
                     ▼
┌──────────────────────────────────────────────────┐
│  Stage 4: DEPLOY                                 │
│  └─ deploy_to_eks (3 min)                        │
│     ├─ Deploy backend                            │
│     └─ Deploy frontend                           │
└──────────────────────────────────────────────────┘
```

**Total Time**: ~12 minutes (with parallel execution)

### GitLab Variables

Add to GitLab CI/CD Variables:

```
# AWS Configuration
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
AWS_REGION=us-east-1
ECR_REGISTRY=<account-id>.dkr.ecr.us-east-1.amazonaws.com
EKS_CLUSTER_NAME=mern-amazona-eks

# Application Secrets (same as before)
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

## Image Optimization

### Backend Image Optimization

**Before**: ~800MB
**After**: ~150MB

Optimizations:
- ✅ Alpine base image (vs full Node.js)
- ✅ Multi-stage build
- ✅ Production dependencies only
- ✅ No dev tools in final image
- ✅ npm cache cleaned

### Frontend Image Optimization

**Before**: ~1.2GB
**After**: ~25MB

Optimizations:
- ✅ Multi-stage build (Node.js → Nginx)
- ✅ Only static files in final image
- ✅ Alpine Nginx
- ✅ No Node.js in final image
- ✅ Gzip compression enabled

## Security Features

### Backend Container
- ✅ Non-root user (nodejs:1001)
- ✅ No privileged mode
- ✅ Dropped all capabilities
- ✅ Health checks
- ✅ Resource limits

### Frontend Container
- ✅ Non-root user (nginx:1001)
- ✅ Read-only root filesystem
- ✅ No privileged mode
- ✅ Dropped all capabilities
- ✅ Custom Nginx config (security headers)

## Resource Allocation

### Backend Pods
```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "500m"
```

### Frontend Pods
```yaml
resources:
  requests:
    memory: "128Mi"
    cpu: "100m"
  limits:
    memory: "256Mi"
    cpu: "200m"
```

**Cost Impact**: Frontend uses 50% less resources than backend

## Scaling Strategy

### Backend Auto-Scaling
- Min: 2 replicas
- Max: 5 replicas
- Trigger: CPU > 70% or Memory > 80%
- Scale-up: Add 1 pod
- Scale-down: Remove 1 pod (after 5 min cooldown)

### Frontend Auto-Scaling
- Min: 2 replicas
- Max: 5 replicas
- Trigger: CPU > 70% or Memory > 80%
- Scale-up: Add 1 pod
- Scale-down: Remove 1 pod (after 5 min cooldown)

## Monitoring

### Backend Metrics
```bash
# CPU/Memory usage
kubectl top pods -n mern-amazona -l app=backend

# Logs
kubectl logs -f deployment/backend -n mern-amazona

# Health
kubectl get pods -n mern-amazona -l app=backend
```

### Frontend Metrics
```bash
# CPU/Memory usage
kubectl top pods -n mern-amazona -l app=frontend

# Logs
kubectl logs -f deployment/frontend -n mern-amazona

# Health
kubectl get pods -n mern-amazona -l app=frontend
```

## Troubleshooting

### Backend Issues

**Pod not starting:**
```bash
kubectl describe pod <backend-pod> -n mern-amazona
kubectl logs <backend-pod> -n mern-amazona
```

**Common causes:**
- MongoDB connection failed
- Missing environment variables
- Port already in use

### Frontend Issues

**Pod not starting:**
```bash
kubectl describe pod <frontend-pod> -n mern-amazona
kubectl logs <frontend-pod> -n mern-amazona
```

**Common causes:**
- Nginx config error
- Missing static files
- Permission issues

### Communication Issues

**Frontend can't reach backend:**
```bash
# Test from frontend pod
kubectl exec -it <frontend-pod> -n mern-amazona -- wget -O- http://backend-service:4000/api/products

# Check service
kubectl get svc backend-service -n mern-amazona
```

## Deployment Commands

### Deploy Backend Only
```bash
kubectl apply -f k8s/backend-deployment.yaml
kubectl rollout status deployment/backend -n mern-amazona
```

### Deploy Frontend Only
```bash
kubectl apply -f k8s/frontend-deployment.yaml
kubectl rollout status deployment/frontend -n mern-amazona
```

### Deploy Both
```bash
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/frontend-deployment.yaml
kubectl rollout status deployment/backend -n mern-amazona
kubectl rollout status deployment/frontend -n mern-amazona
```

### Rollback Backend
```bash
kubectl rollout undo deployment/backend -n mern-amazona
```

### Rollback Frontend
```bash
kubectl rollout undo deployment/frontend -n mern-amazona
```

## Cost Comparison

### Separate Containers
- Backend: 2 pods × 256Mi = 512Mi
- Frontend: 2 pods × 128Mi = 256Mi
- **Total**: 768Mi

### Single Container (Previous)
- Combined: 2 pods × 512Mi = 1024Mi
- **Total**: 1024Mi

**Savings**: ~25% memory reduction

## Best Practices

1. **Always build both images** when dependencies change
2. **Test locally** with docker-compose before pushing
3. **Monitor resource usage** and adjust limits
4. **Keep images small** - remove unnecessary files
5. **Use health checks** for both containers
6. **Scale independently** based on load
7. **Update base images** regularly for security
8. **Review Trivy scans** before deploying

## Quick Reference

```bash
# Build locally
cd backend && docker build -t backend:local .
cd frontend && docker build -t frontend:local .

# Run locally
docker-compose up -d

# Deploy to EKS
git push gitlab main

# Check status
kubectl get pods -n mern-amazona
kubectl get svc -n mern-amazona

# View logs
kubectl logs -f deployment/backend -n mern-amazona
kubectl logs -f deployment/frontend -n mern-amazona

# Scale manually
kubectl scale deployment backend -n mern-amazona --replicas=3
kubectl scale deployment frontend -n mern-amazona --replicas=3
```

## Migration from Single Container

If migrating from single container setup:

1. Update Terraform to create two ECR repositories
2. Update GitLab CI/CD pipeline
3. Create separate Kubernetes deployments
4. Deploy backend first, then frontend
5. Update DNS/LoadBalancer if needed
6. Remove old single-container deployment

## Summary

✅ **Separate Dockerfiles** for frontend and backend
✅ **Optimized images** (150MB backend, 25MB frontend)
✅ **Independent scaling** and deployment
✅ **Better resource utilization** (25% savings)
✅ **Enhanced security** with minimal containers
✅ **Parallel CI/CD** for faster builds
✅ **Production-ready** with health checks and monitoring
