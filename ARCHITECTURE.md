# CI/CD Architecture Diagram

## Complete Pipeline Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              DEVELOPER WORKFLOW                              │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                                      │ git push
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              GITLAB CI/CD                                    │
│                                                                              │
│  ┌────────────┐      ┌────────────┐      ┌────────────┐      ┌──────────┐ │
│  │   BUILD    │─────▶│  SECURITY  │─────▶│    PUSH    │─────▶│  DEPLOY  │ │
│  │            │      │            │      │            │      │          │ │
│  │ • Docker   │      │ • Trivy    │      │ • ECR      │      │ • EKS    │ │
│  │   Build    │      │   Scan     │      │   Login    │      │   Apply  │ │
│  │ • Multi-   │      │ • CVE      │      │ • Tag      │      │ • Rolling│ │
│  │   Stage    │      │   Check    │      │   Image    │      │   Update │ │
│  │ • Optimize │      │ • Report   │      │ • Push     │      │ • Health │ │
│  │            │      │            │      │            │      │   Check  │ │
│  └────────────┘      └────────────┘      └────────────┘      └──────────┘ │
│       │                    │                    │                   │       │
│       │                    │                    │                   │       │
│       ▼                    ▼                    ▼                   ▼       │
│  Docker Image         Security Report      ECR Registry        Kubernetes  │
│  (Artifact)           (Artifact)           (Container)         (Deployed)  │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                           AWS INFRASTRUCTURE                                 │
│                                                                              │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                              VPC (10.0.0.0/16)                        │  │
│  │                                                                        │  │
│  │  ┌─────────────────────┐              ┌─────────────────────┐        │  │
│  │  │   Public Subnet     │              │   Public Subnet     │        │  │
│  │  │   (10.0.2.0/20)     │              │   (10.0.3.0/20)     │        │  │
│  │  │                     │              │                     │        │  │
│  │  │  ┌──────────────┐   │              │  ┌──────────────┐   │        │  │
│  │  │  │ NAT Gateway  │   │              │  │              │   │        │  │
│  │  │  └──────────────┘   │              │  └──────────────┘   │        │  │
│  │  └──────────┬──────────┘              └─────────────────────┘        │  │
│  │             │                                                          │  │
│  │  ┌──────────▼──────────┐              ┌─────────────────────┐        │  │
│  │  │  Private Subnet     │              │  Private Subnet     │        │  │
│  │  │  (10.0.0.0/20)      │              │  (10.0.1.0/20)      │        │  │
│  │  │                     │              │                     │        │  │
│  │  │  ┌──────────────┐   │              │  ┌──────────────┐   │        │  │
│  │  │  │  EKS Node    │   │              │  │  EKS Node    │   │        │  │
│  │  │  │  (t3.small)  │   │              │  │  (t3.small)  │   │        │  │
│  │  │  │  SPOT        │   │              │  │  SPOT        │   │        │  │
│  │  │  └──────┬───────┘   │              │  └──────┬───────┘   │        │  │
│  │  └─────────┼───────────┘              └─────────┼───────────┘        │  │
│  │            │                                     │                     │  │
│  │            └─────────────────┬───────────────────┘                     │  │
│  │                              │                                         │  │
│  │                    ┌─────────▼─────────┐                               │  │
│  │                    │   EKS Cluster     │                               │  │
│  │                    │  Control Plane    │                               │  │
│  │                    └───────────────────┘                               │  │
│  └────────────────────────────────────────────────────────────────────────┘  │
│                                                                              │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                         ECR Repository                                │  │
│  │  • Image Scanning Enabled                                             │  │
│  │  • Lifecycle Policy (Keep 10 images)                                  │  │
│  │  • Encryption: AES256                                                 │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                              │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                      Application Load Balancer                        │  │
│  │  • Health Checks                                                      │  │
│  │  • SSL/TLS Ready                                                      │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         KUBERNETES CLUSTER (EKS)                             │
│                                                                              │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                      Namespace: mern-amazona                          │  │
│  │                                                                        │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │                        Deployment                               │  │  │
│  │  │  • Replicas: 2 (min) - 5 (max)                                  │  │  │
│  │  │  • Strategy: RollingUpdate                                      │  │  │
│  │  │  • Image: ECR/mern-amazona:tag                                  │  │  │
│  │  │                                                                  │  │  │
│  │  │  ┌──────────────┐              ┌──────────────┐                │  │  │
│  │  │  │   Pod 1      │              │   Pod 2      │                │  │  │
│  │  │  │              │              │              │                │  │  │
│  │  │  │ Container:   │              │ Container:   │                │  │  │
│  │  │  │ • Node.js    │              │ • Node.js    │                │  │  │
│  │  │  │ • Port: 4000 │              │ • Port: 4000 │                │  │  │
│  │  │  │ • User: 1001 │              │ • User: 1001 │                │  │  │
│  │  │  │ • CPU: 250m  │              │ • CPU: 250m  │                │  │  │
│  │  │  │ • RAM: 256Mi │              │ • RAM: 256Mi │                │  │  │
│  │  │  │              │              │              │                │  │  │
│  │  │  │ Health:      │              │ Health:      │                │  │  │
│  │  │  │ • Liveness   │              │ • Liveness   │                │  │  │
│  │  │  │ • Readiness  │              │ • Readiness  │                │  │  │
│  │  │  └──────────────┘              └──────────────┘                │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                        │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │                    Service (LoadBalancer)                       │  │  │
│  │  │  • Type: LoadBalancer                                           │  │  │
│  │  │  • Port: 80 → 4000                                              │  │  │
│  │  │  • Session Affinity: ClientIP                                   │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                        │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │          Horizontal Pod Autoscaler (HPA)                        │  │  │
│  │  │  • Min Replicas: 2                                              │  │  │
│  │  │  • Max Replicas: 5                                              │  │  │
│  │  │  • CPU Target: 70%                                              │  │  │
│  │  │  • Memory Target: 80%                                           │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                        │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │                      Secrets                                    │  │  │
│  │  │  • MONGODB_URI                                                  │  │  │
│  │  │  • JWT_SECRET                                                   │  │  │
│  │  │  • API Keys (PayPal, Google, Cloudinary, Mailgun)              │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                        │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │                   Network Policy                                │  │  │
│  │  │  • Ingress: Port 4000                                           │  │  │
│  │  │  • Egress: DNS (53), HTTPS (443), HTTP (80)                    │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                                                                        │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │                   Resource Quota                                │  │  │
│  │  │  • CPU Requests: 2 cores                                        │  │  │
│  │  │  • Memory Requests: 2Gi                                         │  │  │
│  │  │  • CPU Limits: 4 cores                                          │  │  │
│  │  │  • Memory Limits: 4Gi                                           │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  └────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                          EXTERNAL SERVICES                                   │
│                                                                              │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐         │
│  │  MongoDB Atlas   │  │   PayPal API     │  │  Google Maps API │         │
│  │  (Free M0)       │  │                  │  │                  │         │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘         │
│                                                                              │
│  ┌──────────────────┐  ┌──────────────────┐                                │
│  │   Cloudinary     │  │   Mailgun        │                                │
│  │   (Images)       │  │   (Email)        │                                │
│  └──────────────────┘  └──────────────────┘                                │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              END USERS                                       │
│                         (Web Browser / Mobile)                               │
└─────────────────────────────────────────────────────────────────────────────┘
```

## Security Layers

```
┌─────────────────────────────────────────────────────────────────┐
│                        SECURITY LAYERS                           │
│                                                                  │
│  Layer 1: Code Security                                         │
│  ├─ Trivy Vulnerability Scanning                                │
│  ├─ Dependency Auditing (npm audit)                             │
│  └─ No Secrets in Code                                          │
│                                                                  │
│  Layer 2: Container Security                                    │
│  ├─ Non-root User (UID 1001)                                    │
│  ├─ Minimal Base Image (Alpine)                                 │
│  ├─ Dropped Capabilities                                        │
│  └─ Read-only Root Filesystem                                   │
│                                                                  │
│  Layer 3: Network Security                                      │
│  ├─ Network Policies (Ingress/Egress)                           │
│  ├─ Private Subnets for Nodes                                   │
│  ├─ Security Groups                                             │
│  └─ LoadBalancer with Health Checks                             │
│                                                                  │
│  Layer 4: Access Control                                        │
│  ├─ IAM Roles (Least Privilege)                                 │
│  ├─ Kubernetes RBAC                                             │
│  ├─ Namespace Isolation                                         │
│  └─ Resource Quotas                                             │
│                                                                  │
│  Layer 5: Secrets Management                                    │
│  ├─ Kubernetes Secrets (Encrypted)                              │
│  ├─ GitLab Masked Variables                                     │
│  ├─ Environment-based Config                                    │
│  └─ No Hardcoded Credentials                                    │
│                                                                  │
│  Layer 6: Image Security                                        │
│  ├─ ECR Image Scanning                                          │
│  ├─ Trivy in CI/CD Pipeline                                     │
│  ├─ Fail on Critical CVEs                                       │
│  └─ Regular Base Image Updates                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Deployment Flow (Detailed)

```
┌──────────────────────────────────────────────────────────────────┐
│                    DEPLOYMENT SEQUENCE                            │
│                                                                   │
│  1. Developer Commits Code                                       │
│     └─▶ git commit -m "feature"                                  │
│         git push gitlab main                                     │
│                                                                   │
│  2. GitLab Webhook Triggers Pipeline                             │
│     └─▶ .gitlab-ci.yml executed                                  │
│                                                                   │
│  3. BUILD STAGE (5 minutes)                                      │
│     ├─▶ Pull base images                                         │
│     ├─▶ Build frontend (npm run build)                           │
│     ├─▶ Build backend (npm ci)                                   │
│     ├─▶ Create final image                                       │
│     └─▶ Save as artifact                                         │
│                                                                   │
│  4. SECURITY STAGE (2 minutes)                                   │
│     ├─▶ Load Docker image                                        │
│     ├─▶ Run Trivy scan                                           │
│     ├─▶ Check for vulnerabilities                                │
│     │   ├─ LOW/MEDIUM: Warning                                   │
│     │   ├─ HIGH: Warning                                         │
│     │   └─ CRITICAL: FAIL (exit 1)                               │
│     └─▶ Generate report (artifact)                               │
│                                                                   │
│  5. PUSH STAGE (2 minutes)                                       │
│     ├─▶ AWS ECR login                                            │
│     ├─▶ Tag image with commit SHA                                │
│     ├─▶ Tag image as 'latest'                                    │
│     ├─▶ Push to ECR                                              │
│     └─▶ ECR scans image                                          │
│                                                                   │
│  6. DEPLOY STAGE (3 minutes)                                     │
│     ├─▶ Configure kubectl                                        │
│     ├─▶ Apply namespace                                          │
│     ├─▶ Update secrets                                           │
│     ├─▶ Apply deployment                                         │
│     │   ├─ Rolling update strategy                               │
│     │   ├─ Max surge: 1                                          │
│     │   └─ Max unavailable: 0                                    │
│     ├─▶ Apply service                                            │
│     ├─▶ Apply HPA                                                │
│     └─▶ Wait for rollout                                         │
│                                                                   │
│  7. Kubernetes Rolling Update                                    │
│     ├─▶ Create new pod (Pod 3)                                   │
│     ├─▶ Wait for readiness probe                                 │
│     ├─▶ Add to service endpoints                                 │
│     ├─▶ Terminate old pod (Pod 1)                                │
│     ├─▶ Create new pod (Pod 4)                                   │
│     ├─▶ Wait for readiness probe                                 │
│     ├─▶ Add to service endpoints                                 │
│     └─▶ Terminate old pod (Pod 2)                                │
│                                                                   │
│  8. Health Checks                                                │
│     ├─▶ Liveness probe (every 10s)                               │
│     │   └─ GET /api/products                                     │
│     └─▶ Readiness probe (every 5s)                               │
│         └─ GET /api/products                                     │
│                                                                   │
│  9. LoadBalancer Updates                                         │
│     ├─▶ Remove unhealthy targets                                 │
│     ├─▶ Add healthy targets                                      │
│     └─▶ Route traffic to new pods                                │
│                                                                   │
│  10. Deployment Complete ✓                                       │
│      └─▶ Zero downtime achieved!                                 │
└──────────────────────────────────────────────────────────────────┘
```

## Auto-Scaling Flow

```
┌──────────────────────────────────────────────────────────────────┐
│                    AUTO-SCALING BEHAVIOR                          │
│                                                                   │
│  Normal Load (CPU < 70%, Memory < 80%)                           │
│  ┌────────────┐  ┌────────────┐                                 │
│  │   Pod 1    │  │   Pod 2    │                                 │
│  │  CPU: 50%  │  │  CPU: 50%  │                                 │
│  │  RAM: 60%  │  │  RAM: 60%  │                                 │
│  └────────────┘  └────────────┘                                 │
│                                                                   │
│  ─────────────────────────────────────────────────────────────  │
│                                                                   │
│  High Load (CPU > 70% or Memory > 80%)                           │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐                │
│  │   Pod 1    │  │   Pod 2    │  │   Pod 3    │                │
│  │  CPU: 75%  │  │  CPU: 75%  │  │  CPU: 40%  │  ← New Pod     │
│  │  RAM: 85%  │  │  RAM: 85%  │  │  RAM: 50%  │                │
│  └────────────┘  └────────────┘  └────────────┘                │
│                                                                   │
│  HPA Decision:                                                   │
│  • Current: 2 pods                                               │
│  • Target: 3 pods (scale up)                                     │
│  • Reason: CPU > 70%                                             │
│  • Action: Create 1 new pod                                      │
│                                                                   │
│  ─────────────────────────────────────────────────────────────  │
│                                                                   │
│  Very High Load (CPU > 70%, Memory > 80%)                        │
│  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐             │
│  │ Pod1 │  │ Pod2 │  │ Pod3 │  │ Pod4 │  │ Pod5 │             │
│  │ 80%  │  │ 80%  │  │ 80%  │  │ 80%  │  │ 60%  │             │
│  └──────┘  └──────┘  └──────┘  └──────┘  └──────┘             │
│                                                                   │
│  HPA Decision:                                                   │
│  • Current: 5 pods (MAX REACHED)                                 │
│  • Cannot scale further                                          │
│  • Consider: Increase max replicas or vertical scaling          │
│                                                                   │
│  ─────────────────────────────────────────────────────────────  │
│                                                                   │
│  Load Decreased (CPU < 70%, Memory < 80%)                        │
│  ┌────────────┐  ┌────────────┐                                 │
│  │   Pod 1    │  │   Pod 2    │                                 │
│  │  CPU: 40%  │  │  CPU: 40%  │                                 │
│  │  RAM: 50%  │  │  RAM: 50%  │                                 │
│  └────────────┘  └────────────┘                                 │
│                                                                   │
│  HPA Decision:                                                   │
│  • Current: 5 pods                                               │
│  • Target: 2 pods (scale down)                                   │
│  • Reason: CPU < 70%, Memory < 80%                               │
│  • Action: Terminate 3 pods gracefully                           │
│  • Wait: 5 minutes (cooldown period)                             │
└──────────────────────────────────────────────────────────────────┘
```

## Cost Breakdown

```
┌──────────────────────────────────────────────────────────────────┐
│                    MONTHLY COST BREAKDOWN                         │
│                                                                   │
│  AWS Services:                                                   │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ EKS Control Plane                              $73.00      │ │
│  │ ├─ 1 cluster × $0.10/hour × 730 hours                     │ │
│  │ └─ Fixed cost (cannot be reduced)                         │ │
│  ├────────────────────────────────────────────────────────────┤ │
│  │ EC2 Spot Instances                             $15-20     │ │
│  │ ├─ 2 × t3.small spot instances                            │ │
│  │ ├─ ~$0.0104/hour × 730 hours × 2                          │ │
│  │ └─ 70-90% savings vs on-demand                            │ │
│  ├────────────────────────────────────────────────────────────┤ │
│  │ NAT Gateway                                    $32.00     │ │
│  │ ├─ 1 gateway × $0.045/hour × 730 hours                    │ │
│  │ └─ Single gateway (not per AZ)                            │ │
│  ├────────────────────────────────────────────────────────────┤ │
│  │ Application Load Balancer                      $16.00     │ │
│  │ ├─ 1 ALB × $0.0225/hour × 730 hours                       │ │
│  │ └─ Shared across services                                 │ │
│  ├────────────────────────────────────────────────────────────┤ │
│  │ ECR Storage                                    $0.50      │ │
│  │ ├─ ~5GB × $0.10/GB                                        │ │
│  │ └─ Lifecycle policy (keep 10 images)                      │ │
│  ├────────────────────────────────────────────────────────────┤ │
│  │ Data Transfer                                  $5.00      │ │
│  │ ├─ ~50GB × $0.09/GB                                       │ │
│  │ └─ First 100GB free (first year)                          │ │
│  ├────────────────────────────────────────────────────────────┤ │
│  │ S3 (Terraform State)                           $0.50      │ │
│  │ └─ Minimal storage + versioning                           │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                   │
│  TOTAL AWS:                                       $142-147/month │
│                                                                   │
│  External Services (Free Tiers):                                 │
│  ├─ MongoDB Atlas M0                              $0.00         │
│  ├─ GitLab.com (Free tier)                        $0.00         │
│  ├─ Cloudinary (Free tier)                        $0.00         │
│  └─ Mailgun (Free tier)                           $0.00         │
│                                                                   │
│  GRAND TOTAL:                                     $142-147/month │
└──────────────────────────────────────────────────────────────────┘
```

## Monitoring & Observability

```
┌──────────────────────────────────────────────────────────────────┐
│                    MONITORING STACK                               │
│                                                                   │
│  Application Metrics:                                            │
│  ├─ kubectl top pods (CPU/Memory usage)                          │
│  ├─ kubectl get hpa (Auto-scaling status)                        │
│  └─ kubectl get events (Cluster events)                          │
│                                                                   │
│  Application Logs:                                               │
│  ├─ kubectl logs -f deployment/mern-amazona                      │
│  ├─ GitLab CI/CD pipeline logs                                   │
│  └─ CloudWatch Logs (optional)                                   │
│                                                                   │
│  Infrastructure Metrics:                                         │
│  ├─ AWS CloudWatch (EKS, EC2, LoadBalancer)                      │
│  ├─ AWS Cost Explorer (Cost tracking)                            │
│  └─ Terraform state (Infrastructure changes)                     │
│                                                                   │
│  Security Monitoring:                                            │
│  ├─ Trivy scan reports (GitLab artifacts)                        │
│  ├─ ECR image scan results                                       │
│  └─ Kubernetes security events                                   │
│                                                                   │
│  Alerting (Optional):                                            │
│  ├─ AWS CloudWatch Alarms                                        │
│  ├─ AWS Budgets (Cost alerts)                                    │
│  └─ GitLab pipeline notifications                                │
└──────────────────────────────────────────────────────────────────┘
```

This architecture provides:
✅ High Availability
✅ Auto-Scaling
✅ Security
✅ Cost Optimization
✅ Zero Downtime Deployments
✅ Automated CI/CD
✅ Monitoring & Logging
