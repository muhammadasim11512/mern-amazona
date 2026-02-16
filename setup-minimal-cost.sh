#!/bin/bash

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}"
cat << "EOF"
╔══════════════════════════════════════════════════════════════╗
║     MINIMAL COST SETUP - 3 HOURS < $0.50                     ║
╚══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo -e "${YELLOW}⚠️  This will configure for MINIMAL COST:${NC}"
echo "  • Single t3.micro spot instance (instead of 2× t3.small)"
echo "  • Single replica per service (instead of 2)"
echo "  • No auto-scaling"
echo ""
echo -e "${GREEN}💰 Estimated cost: ~\$0.45 for 3 hours${NC}"
echo ""
read -p "Continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Cancelled."
    exit 0
fi

cd /home/muhammad/circle-ci-project/mern-amazona

# Backup original files
echo "📦 Creating backups..."
cp terraform/main.tf terraform/main.tf.backup
cp k8s/backend-deployment.yaml k8s/backend-deployment.yaml.backup
cp k8s/frontend-deployment.yaml k8s/frontend-deployment.yaml.backup

# Update Terraform - Change to t3.micro and single node
echo "🔧 Updating Terraform configuration..."
sed -i 's/instance_types = \["t3.small"\]/instance_types = ["t3.micro"]/' terraform/main.tf
sed -i 's/desired_size = 2/desired_size = 1/' terraform/main.tf
sed -i 's/max_size     = 3/max_size     = 1/' terraform/main.tf

# Update Backend Deployment - Single replica
echo "🔧 Updating Backend deployment..."
sed -i 's/replicas: 2/replicas: 1/' k8s/backend-deployment.yaml
sed -i '0,/minReplicas: 2/s//minReplicas: 1/' k8s/backend-deployment.yaml
sed -i '0,/maxReplicas: 5/s//maxReplicas: 1/' k8s/backend-deployment.yaml

# Update Frontend Deployment - Single replica
echo "🔧 Updating Frontend deployment..."
sed -i 's/replicas: 2/replicas: 1/' k8s/frontend-deployment.yaml
sed -i '0,/minReplicas: 2/s//minReplicas: 1/' k8s/frontend-deployment.yaml
sed -i '0,/maxReplicas: 5/s//maxReplicas: 1/' k8s/frontend-deployment.yaml

# Reduce resource requests for t3.micro
echo "🔧 Reducing resource requests..."
sed -i 's/memory: "256Mi"/memory: "128Mi"/' k8s/backend-deployment.yaml
sed -i 's/cpu: "250m"/cpu: "100m"/' k8s/backend-deployment.yaml
sed -i 's/memory: "512Mi"/memory: "256Mi"/' k8s/backend-deployment.yaml
sed -i 's/cpu: "500m"/cpu: "200m"/' k8s/backend-deployment.yaml

sed -i 's/memory: "128Mi"/memory: "64Mi"/' k8s/frontend-deployment.yaml
sed -i 's/cpu: "100m"/cpu: "50m"/' k8s/frontend-deployment.yaml
sed -i 's/memory: "256Mi"/memory: "128Mi"/' k8s/frontend-deployment.yaml
sed -i 's/cpu: "200m"/cpu: "100m"/' k8s/frontend-deployment.yaml

echo ""
echo -e "${GREEN}✅ Minimal cost configuration applied!${NC}"
echo ""
echo "📊 Configuration Summary:"
echo "  • Instance: 1× t3.micro spot (~\$0.003/hour)"
echo "  • Backend: 1 replica (128Mi RAM, 100m CPU)"
echo "  • Frontend: 1 replica (64Mi RAM, 50m CPU)"
echo "  • No auto-scaling"
echo ""
echo "💰 Cost Breakdown (3 hours):"
echo "  • EKS Control Plane: \$0.30"
echo "  • EC2 t3.micro spot: \$0.009"
echo "  • NAT Gateway: \$0.135"
echo "  • Data Transfer: \$0.01"
echo "  ─────────────────────────"
echo "  • TOTAL: ~\$0.45 ✅"
echo ""
echo -e "${YELLOW}⚠️  IMPORTANT REMINDERS:${NC}"
echo "  1. This is for DEMO/TESTING only (not production)"
echo "  2. DESTROY resources after 3 hours to avoid charges"
echo "  3. Set billing alert at \$0.50"
echo ""
echo "Next steps:"
echo "  1. Deploy: cd terraform && terraform apply"
echo "  2. Use for 3 hours"
echo "  3. DESTROY: cd terraform && terraform destroy"
echo ""
echo "To restore original configuration:"
echo "  mv terraform/main.tf.backup terraform/main.tf"
echo "  mv k8s/backend-deployment.yaml.backup k8s/backend-deployment.yaml"
echo "  mv k8s/frontend-deployment.yaml.backup k8s/frontend-deployment.yaml"
echo ""
