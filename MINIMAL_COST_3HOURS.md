# 💰 ULTRA-MINIMAL COST SETUP - 3 HOURS < $0.50

## Cost Breakdown for 3 Hours

```
EKS Control Plane:     $0.10/hour × 3 = $0.30
EC2 t3.micro Spot:     $0.0031/hour × 3 = $0.009
NAT Gateway:           $0.045/hour × 3 = $0.135
Data Transfer:         ~$0.01
────────────────────────────────────────────
TOTAL:                 ~$0.45 for 3 hours ✅
```

## Changes from Default Setup

### 1. Use t3.micro instead of t3.small
### 2. Single node instead of 2
### 3. Single replica for each service
### 4. No auto-scaling (fixed replicas)

---

## STEP 1: Update Terraform for Minimal Cost

```bash
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
```

Create `terraform.tfvars` with minimal settings:

```hcl
aws_region   = "us-east-1"
project_name = "mern-amazona"
cluster_name = "mern-amazona-eks"
environment  = "demo"
vpc_cidr     = "10.0.0.0/16"

tags = {
  Project     = "mern-amazona"
  Environment = "demo"
  ManagedBy   = "terraform"
  Purpose     = "3-hour-demo"
}
```

Update `terraform/main.tf` - Change node group configuration:

Find this section:
```hcl
eks_managed_node_groups = {
  spot = {
    name           = "${var.cluster_name}-spot"
    instance_types = ["t3.small"]
    capacity_type  = "SPOT"

    min_size     = 1
    max_size     = 3
    desired_size = 2
```

Replace with:
```hcl
eks_managed_node_groups = {
  spot = {
    name           = "${var.cluster_name}-spot"
    instance_types = ["t3.micro"]  # Changed from t3.small
    capacity_type  = "SPOT"

    min_size     = 1
    max_size     = 1  # Changed from 3
    desired_size = 1  # Changed from 2
```

---

## STEP 2: Update Kubernetes Manifests for Single Replica

### Backend Deployment

Edit `k8s/backend-deployment.yaml`:

Change:
```yaml
spec:
  replicas: 2
```

To:
```yaml
spec:
  replicas: 1  # Single replica for demo
```

Change HPA:
```yaml
spec:
  minReplicas: 2
  maxReplicas: 5
```

To:
```yaml
spec:
  minReplicas: 1  # Single replica
  maxReplicas: 1  # No scaling
```

### Frontend Deployment

Edit `k8s/frontend-deployment.yaml`:

Change:
```yaml
spec:
  replicas: 2
```

To:
```yaml
spec:
  replicas: 1  # Single replica for demo
```

Change HPA:
```yaml
spec:
  minReplicas: 2
  maxReplicas: 5
```

To:
```yaml
spec:
  minReplicas: 1  # Single replica
  maxReplicas: 1  # No scaling
```

---

## STEP 3: Deploy with Minimal Cost

```bash
# Deploy infrastructure
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
terraform init
terraform apply -auto-approve

# Configure kubectl
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks

# Push to GitLab (pipeline will deploy)
cd /home/muhammad/circle-ci-project/mern-amazona
git add .
git commit -m "Minimal cost setup for 3-hour demo"
git push gitlab main
```

---

## STEP 4: Verify Minimal Setup

```bash
# Check single node
kubectl get nodes
# Should show: 1 node (t3.micro)

# Check single replica pods
kubectl get pods -n mern-amazona
# Should show: 1 backend pod + 1 frontend pod

# Check HPA (should show min=1, max=1)
kubectl get hpa -n mern-amazona
```

---

## STEP 5: Destroy After 3 Hours

**IMPORTANT: Destroy resources after demo to avoid charges!**

```bash
# Delete Kubernetes resources
kubectl delete namespace mern-amazona

# Destroy infrastructure
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
terraform destroy -auto-approve

# Verify everything is deleted
aws eks list-clusters --region us-east-1
aws ec2 describe-instances --region us-east-1 --filters "Name=tag:Project,Values=mern-amazona"
```

---

## Cost Comparison

### Default Setup (Monthly)
```
EKS:           $73.00
EC2 (2×small): $15-20
NAT:           $32.00
LB:            $16.00
Total/month:   ~$141
```

### Minimal Setup (3 Hours)
```
EKS:           $0.30
EC2 (1×micro): $0.009
NAT:           $0.135
LB:            $0.01
Total/3hrs:    ~$0.45 ✅
```

### Savings: 99.7% cheaper for demo!

---

## Alternative: Even Cheaper Options

### Option 1: Use Fargate Spot (No EC2)
```
Cost: ~$0.40 for 3 hours
```

### Option 2: Use ECS instead of EKS
```
Cost: ~$0.15 for 3 hours (no control plane cost)
```

### Option 3: Use Docker Compose on Single EC2
```
Cost: ~$0.01 for 3 hours (t3.micro spot)
```

---

## Quick Commands for Minimal Setup

```bash
# 1. Update Terraform
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
# Edit main.tf: Change t3.small → t3.micro, desired_size: 2 → 1

# 2. Update Kubernetes
cd /home/muhammad/circle-ci-project/mern-amazona/k8s
# Edit backend-deployment.yaml: replicas: 2 → 1, minReplicas: 2 → 1
# Edit frontend-deployment.yaml: replicas: 2 → 1, minReplicas: 2 → 1

# 3. Deploy
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
terraform apply -auto-approve

# 4. After 3 hours - DESTROY!
terraform destroy -auto-approve
```

---

## Automated Minimal Setup Script

```bash
#!/bin/bash

echo "🎯 Setting up MINIMAL COST configuration..."

# Update Terraform
cd /home/muhammad/circle-ci-project/mern-amazona/terraform
sed -i 's/instance_types = \["t3.small"\]/instance_types = ["t3.micro"]/' main.tf
sed -i 's/desired_size = 2/desired_size = 1/' main.tf
sed -i 's/max_size     = 3/max_size     = 1/' main.tf

# Update Backend
cd /home/muhammad/circle-ci-project/mern-amazona/k8s
sed -i 's/replicas: 2/replicas: 1/' backend-deployment.yaml
sed -i 's/minReplicas: 2/minReplicas: 1/' backend-deployment.yaml
sed -i 's/maxReplicas: 5/maxReplicas: 1/' backend-deployment.yaml

# Update Frontend
sed -i 's/replicas: 2/replicas: 1/' frontend-deployment.yaml
sed -i 's/minReplicas: 2/minReplicas: 1/' frontend-deployment.yaml
sed -i 's/maxReplicas: 5/maxReplicas: 1/' frontend-deployment.yaml

echo "✅ Minimal cost configuration applied!"
echo "💰 Estimated cost: ~$0.45 for 3 hours"
echo ""
echo "Deploy with:"
echo "  cd terraform && terraform apply"
echo ""
echo "⚠️  REMEMBER: Destroy after 3 hours!"
echo "  cd terraform && terraform destroy"
```

Save as `setup-minimal-cost.sh` and run:

```bash
chmod +x setup-minimal-cost.sh
./setup-minimal-cost.sh
```

---

## Cost Monitoring

```bash
# Check current costs
aws ce get-cost-and-usage \
  --time-period Start=2024-01-01,End=2024-01-02 \
  --granularity HOURLY \
  --metrics BlendedCost \
  --group-by Type=SERVICE

# Set up billing alert
aws budgets create-budget \
  --account-id $(aws sts get-caller-identity --query Account --output text) \
  --budget file://budget.json
```

Create `budget.json`:
```json
{
  "BudgetName": "3-hour-demo-budget",
  "BudgetLimit": {
    "Amount": "0.50",
    "Unit": "USD"
  },
  "TimeUnit": "DAILY",
  "BudgetType": "COST"
}
```

---

## Cleanup Checklist

After 3 hours, verify everything is deleted:

```bash
# ✅ Delete namespace
kubectl delete namespace mern-amazona

# ✅ Destroy Terraform
cd terraform && terraform destroy -auto-approve

# ✅ Verify EKS deleted
aws eks list-clusters --region us-east-1

# ✅ Verify EC2 deleted
aws ec2 describe-instances --region us-east-1 \
  --filters "Name=tag:Project,Values=mern-amazona" \
  --query 'Reservations[].Instances[].State.Name'

# ✅ Verify NAT Gateway deleted
aws ec2 describe-nat-gateways --region us-east-1 \
  --filter "Name=tag:Project,Values=mern-amazona"

# ✅ Verify LoadBalancer deleted
aws elbv2 describe-load-balancers --region us-east-1

# ✅ Delete ECR images
aws ecr batch-delete-image \
  --repository-name mern-amazona-backend \
  --image-ids imageTag=latest --region us-east-1

aws ecr batch-delete-image \
  --repository-name mern-amazona-frontend \
  --image-ids imageTag=latest --region us-east-1
```

---

## Summary

### For 3-Hour Demo:
- ✅ Cost: **~$0.45** (under $0.50)
- ✅ Single t3.micro spot instance
- ✅ Single replica per service
- ✅ No auto-scaling
- ✅ Fully functional

### Remember:
1. **Deploy** → Use for 3 hours → **Destroy immediately**
2. Set billing alert at $0.50
3. Verify all resources deleted
4. Check AWS billing dashboard

---

**🎯 Goal Achieved: 3-hour demo for less than $0.50!**
