#!/bin/bash
set -e

echo "╔════════════════════════════════════════════════════════════╗"
echo "║         MERN Amazona - Complete Deployment                 ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

read -p "GitLab username: " GITLAB_USER
read -p "Deployment type (1=Minimal $0.45/3hrs, 2=Production $141/mo): " DEPLOY_TYPE

cd /home/muhammad/circle-ci-project/mern-amazona

echo ""
echo "[1/6] Initializing Git..."
git init
git add .
git commit -m "Production deployment setup" || true

echo ""
echo "[2/6] Pushing to GitLab..."
git remote add gitlab https://gitlab.com/$GITLAB_USER/mern-amazona.git 2>/dev/null || git remote set-url gitlab https://gitlab.com/$GITLAB_USER/mern-amazona.git
git push -u gitlab main

echo ""
echo "[3/6] Configuring deployment type..."
if [ "$DEPLOY_TYPE" = "1" ]; then
    ./setup-minimal-cost.sh
fi

echo ""
echo "[4/6] Deploying infrastructure..."
cd terraform
terraform init
terraform apply -auto-approve

echo ""
echo "[5/6] Configuring kubectl..."
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks

echo ""
echo "[6/6] Verifying deployment..."
kubectl get nodes
kubectl get pods -n mern-amazona 2>/dev/null || echo "Waiting for pipeline..."

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                    Deployment Complete                     ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo "1. Configure GitLab CI/CD variables (see COMMANDS.md)"
echo "2. Monitor pipeline: https://gitlab.com/$GITLAB_USER/mern-amazona/-/pipelines"
echo "3. Get app URL: kubectl get svc frontend-service -n mern-amazona"
echo ""
if [ "$DEPLOY_TYPE" = "1" ]; then
    echo "⚠️  IMPORTANT: Destroy after 3 hours with: cd terraform && terraform destroy"
fi
