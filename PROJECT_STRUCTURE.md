# Project Structure

```
mern-amazona/
├── backend/                      # Node.js backend
│   ├── models/                   # MongoDB models
│   ├── routes/                   # API routes
│   ├── server.js                 # Main server file
│   └── package.json
│
├── frontend/                     # React frontend
│   ├── src/
│   ├── public/
│   └── package.json
│
├── terraform/                    # Infrastructure as Code
│   ├── main.tf                   # Main Terraform configuration
│   ├── variables.tf              # Variable definitions
│   ├── outputs.tf                # Output values
│   └── terraform.tfvars.example  # Example variables
│
├── k8s/                          # Kubernetes manifests
│   ├── namespace.yaml            # Namespace definition
│   ├── secret.yaml               # Application secrets
│   ├── deployment.yaml           # Application deployment
│   ├── service.yaml              # LoadBalancer service
│   ├── hpa.yaml                  # Horizontal Pod Autoscaler
│   ├── network-policy.yaml       # Network security policy
│   └── resource-quota.yaml       # Resource limits
│
├── .gitlab-ci.yml                # GitLab CI/CD pipeline
├── Dockerfile                    # Multi-stage Docker build
├── .dockerignore                 # Docker ignore patterns
├── deploy-infrastructure.sh      # Infrastructure deployment script
│
├── DEPLOYMENT.md                 # Complete deployment guide
├── GITLAB_VARIABLES.md           # GitLab variables setup
├── COST_OPTIMIZATION.md          # Cost reduction strategies
├── TROUBLESHOOTING.md            # Common issues and solutions
├── QUICK_REFERENCE.md            # Quick command reference
└── README.md                     # Project overview
```

## File Descriptions

### Infrastructure Files

**terraform/main.tf**
- VPC with public/private subnets
- EKS cluster with spot instances
- ECR repository with scanning
- IAM users and policies
- S3 bucket for Terraform state

**terraform/variables.tf**
- Configurable parameters
- Default values for cost optimization
- Region, cluster name, instance types

**terraform/outputs.tf**
- ECR repository URL
- EKS cluster details
- GitLab CI credentials
- AWS region

### Kubernetes Files

**k8s/namespace.yaml**
- Creates isolated namespace for application

**k8s/secret.yaml**
- Stores sensitive configuration
- MongoDB URI, API keys, JWT secret

**k8s/deployment.yaml**
- Application deployment with 2 replicas
- Security context (non-root user)
- Resource limits and requests
- Health checks (liveness/readiness)
- Rolling update strategy

**k8s/service.yaml**
- LoadBalancer service
- Exposes application on port 80
- Routes traffic to pods

**k8s/hpa.yaml**
- Auto-scaling based on CPU/memory
- Min 2, max 5 replicas
- 70% CPU, 80% memory thresholds

**k8s/network-policy.yaml**
- Network security rules
- Ingress/egress traffic control

**k8s/resource-quota.yaml**
- Namespace resource limits
- Cost control mechanism

### CI/CD Files

**.gitlab-ci.yml**
- 4-stage pipeline: build, security, push, deploy
- Trivy vulnerability scanning
- ECR image push
- EKS deployment
- Rollback capability

**Dockerfile**
- Multi-stage build for optimization
- Frontend build stage
- Backend build stage
- Final production image
- Non-root user (nodejs:1001)
- Alpine base for minimal size

**.dockerignore**
- Excludes unnecessary files
- Reduces image size
- Faster builds

### Documentation Files

**DEPLOYMENT.md**
- Complete step-by-step deployment guide
- Prerequisites and setup
- Infrastructure deployment
- GitLab configuration
- Application deployment
- Verification steps

**GITLAB_VARIABLES.md**
- Required CI/CD variables
- How to obtain each value
- Security best practices
- Quick setup script

**COST_OPTIMIZATION.md**
- Current cost breakdown
- Cost reduction strategies
- Alternative setups
- Monitoring and alerts
- Free tier alternatives

**TROUBLESHOOTING.md**
- Common issues and solutions
- Debugging commands
- Recovery procedures
- Emergency contacts

**QUICK_REFERENCE.md**
- Quick command reference
- Daily operations
- Emergency procedures
- Useful URLs

### Scripts

**deploy-infrastructure.sh**
- Automated infrastructure deployment
- Prerequisites check
- Terraform initialization
- Apply with confirmation
- Output important values

## Technology Stack

### Frontend
- React 18
- React Router
- React Bootstrap
- Axios
- PayPal SDK
- Google Maps API

### Backend
- Node.js 18
- Express.js
- MongoDB with Mongoose
- JWT authentication
- Cloudinary (image upload)
- Mailgun (email)

### Infrastructure
- AWS EKS (Kubernetes)
- AWS ECR (Container Registry)
- AWS VPC (Networking)
- AWS S3 (Terraform state)
- Terraform (IaC)

### CI/CD
- GitLab CI/CD
- Docker
- Trivy (Security scanning)
- kubectl (Kubernetes CLI)

### Security
- Trivy vulnerability scanning
- Non-root containers
- Kubernetes secrets
- Network policies
- Resource quotas
- Image scanning on push

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                         GitLab CI/CD                         │
│  ┌──────┐  ┌──────────┐  ┌──────┐  ┌────────────────┐     │
│  │Build │→ │ Security │→ │ Push │→ │ Deploy to EKS  │     │
│  └──────┘  └──────────┘  └──────┘  └────────────────┘     │
│                ↓ Trivy       ↓              ↓               │
└────────────────┼─────────────┼──────────────┼───────────────┘
                 │             │              │
                 ↓             ↓              ↓
         ┌──────────┐   ┌──────────┐   ┌──────────┐
         │  Scan    │   │   ECR    │   │   EKS    │
         │  Report  │   │  Image   │   │ Cluster  │
         └──────────┘   └──────────┘   └─────┬────┘
                                              │
                    ┌─────────────────────────┼─────────────┐
                    │                         │             │
              ┌─────▼─────┐           ┌──────▼──────┐     │
              │    Pod    │           │    Pod      │     │
              │  (App)    │           │   (App)     │     │
              └─────┬─────┘           └──────┬──────┘     │
                    │                        │             │
                    └────────────┬───────────┘             │
                                 │                         │
                          ┌──────▼──────┐                  │
                          │ LoadBalancer│                  │
                          └──────┬──────┘                  │
                                 │                         │
                          ┌──────▼──────┐                  │
                          │   Internet  │                  │
                          └─────────────┘                  │
                                                           │
                    ┌──────────────────────────────────────┘
                    │
              ┌─────▼─────┐
              │  MongoDB  │
              │   Atlas   │
              └───────────┘
```

## Security Features

1. **Container Security**
   - Non-root user execution
   - Minimal base image (Alpine)
   - No privileged containers
   - Read-only root filesystem

2. **Network Security**
   - Network policies
   - Private subnets for nodes
   - Security groups
   - LoadBalancer for controlled access

3. **Secrets Management**
   - Kubernetes secrets
   - GitLab masked variables
   - No secrets in code/images
   - Encrypted at rest

4. **Image Security**
   - Trivy vulnerability scanning
   - ECR image scanning
   - Pipeline fails on critical CVEs
   - Regular base image updates

5. **Access Control**
   - IAM roles and policies
   - RBAC in Kubernetes
   - Least privilege principle

## Cost Optimization

1. **Compute**
   - Spot instances (70-90% savings)
   - t3.small instances (minimal size)
   - Auto-scaling (scale to demand)

2. **Networking**
   - Single NAT gateway
   - Efficient routing

3. **Storage**
   - ECR lifecycle policies
   - Minimal image sizes

4. **Monitoring**
   - Resource quotas
   - Cost alerts
   - Usage tracking

## Deployment Flow

1. **Developer pushes code** to GitLab
2. **GitLab CI/CD triggers** pipeline
3. **Build stage** creates Docker image
4. **Security stage** scans with Trivy
5. **Push stage** uploads to ECR
6. **Deploy stage** updates EKS
7. **Kubernetes** performs rolling update
8. **LoadBalancer** routes traffic to new pods
9. **Application** is live with zero downtime

## Monitoring

- **Application Logs**: kubectl logs
- **Cluster Metrics**: kubectl top
- **AWS CloudWatch**: Centralized logging
- **Cost Explorer**: Cost tracking
- **GitLab Pipelines**: CI/CD monitoring

## Backup Strategy

- **MongoDB**: Atlas automated backups
- **Terraform State**: S3 with versioning
- **Container Images**: ECR with lifecycle
- **Configuration**: Git repository

## Disaster Recovery

1. **Application failure**: Automatic pod restart
2. **Node failure**: Kubernetes reschedules pods
3. **Database failure**: MongoDB Atlas failover
4. **Region failure**: Multi-region setup (optional)
5. **Complete failure**: Terraform rebuild

## Scaling Strategy

- **Horizontal**: HPA scales pods (2-5)
- **Vertical**: Adjust resource limits
- **Cluster**: Add more nodes
- **Database**: MongoDB Atlas auto-scaling

## Maintenance

- **Weekly**: Review security scans
- **Monthly**: Update dependencies
- **Quarterly**: Review costs
- **Yearly**: Infrastructure audit

## Future Enhancements

- [ ] Multi-region deployment
- [ ] Blue-green deployments
- [ ] Canary releases
- [ ] Service mesh (Istio)
- [ ] Prometheus monitoring
- [ ] Grafana dashboards
- [ ] ELK stack for logging
- [ ] ArgoCD for GitOps
- [ ] Cert-manager for SSL
- [ ] External DNS
