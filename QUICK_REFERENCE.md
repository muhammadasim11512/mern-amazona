# Quick Reference - MERN Amazona CI/CD

## One-Time Setup

```bash
# 1. Deploy Infrastructure
cd terraform
terraform init
terraform apply
terraform output -json > ../outputs.json

# 2. Configure kubectl
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks

# 3. Add GitLab Variables (see GITLAB_VARIABLES.md)

# 4. Push to GitLab
git remote add gitlab https://gitlab.com/username/mern-amazona.git
git push gitlab main
```

## Daily Operations

```bash
# Check application status
kubectl get pods -n mern-amazona

# View logs
kubectl logs -f deployment/mern-amazona -n mern-amazona

# Scale application
kubectl scale deployment mern-amazona -n mern-amazona --replicas=3

# Check HPA
kubectl get hpa -n mern-amazona

# Get application URL
kubectl get svc mern-amazona-service -n mern-amazona
```

## Deployment

```bash
# Deploy new version (automatic via GitLab)
git add .
git commit -m "Update feature"
git push gitlab main

# Manual deployment
kubectl set image deployment/mern-amazona mern-amazona=$ECR_REGISTRY/$ECR_REPOSITORY:$TAG -n mern-amazona

# Check rollout status
kubectl rollout status deployment/mern-amazona -n mern-amazona
```

## Rollback

```bash
# Rollback to previous version
kubectl rollout undo deployment/mern-amazona -n mern-amazona

# View rollout history
kubectl rollout history deployment/mern-amazona -n mern-amazona

# Rollback to specific revision
kubectl rollout undo deployment/mern-amazona -n mern-amazona --to-revision=2
```

## Debugging

```bash
# Describe pod
kubectl describe pod <pod-name> -n mern-amazona

# Get events
kubectl get events -n mern-amazona --sort-by='.lastTimestamp'

# Execute command in pod
kubectl exec -it <pod-name> -n mern-amazona -- /bin/sh

# Port forward
kubectl port-forward svc/mern-amazona-service 8080:80 -n mern-amazona

# Check resource usage
kubectl top pods -n mern-amazona
kubectl top nodes
```

## Security

```bash
# Scan image locally
trivy image $ECR_REGISTRY/$ECR_REPOSITORY:latest

# Check secrets
kubectl get secrets -n mern-amazona

# Update secret
kubectl delete secret app-secrets -n mern-amazona
kubectl apply -f k8s/secret.yaml

# Audit dependencies
cd backend && npm audit
cd frontend && npm audit
```

## Cost Management

```bash
# Check running instances
aws ec2 describe-instances --filters "Name=tag:kubernetes.io/cluster/mern-amazona-eks,Values=owned"

# Scale down for cost savings
kubectl scale deployment mern-amazona -n mern-amazona --replicas=1

# Stop cluster (development only)
terraform destroy -target=module.eks
```

## Monitoring

```bash
# Watch pods
kubectl get pods -n mern-amazona -w

# Watch HPA
kubectl get hpa -n mern-amazona -w

# Stream logs
kubectl logs -f deployment/mern-amazona -n mern-amazona --tail=100

# Check cluster info
kubectl cluster-info
kubectl get nodes
```

## Terraform

```bash
# Plan changes
cd terraform
terraform plan

# Apply changes
terraform apply

# Destroy infrastructure
terraform destroy

# View outputs
terraform output
terraform output ecr_repository_url
```

## GitLab CI/CD

```bash
# View pipeline status
# Go to: GitLab > CI/CD > Pipelines

# Retry failed job
# Click on failed job > Retry

# Manual rollback
# Go to: Pipeline > Rollback job > Play

# View artifacts
# Pipeline > Job > Browse artifacts
```

## Database

```bash
# Seed database
curl http://$APP_URL/api/seed

# Connect to MongoDB
mongosh "$MONGODB_URI"

# Backup (MongoDB Atlas)
# Go to: Atlas Console > Clusters > Backup > Take Snapshot

# Restore
# Atlas Console > Clusters > Backup > Restore
```

## Useful URLs

- **GitLab**: https://gitlab.com/username/mern-amazona
- **AWS Console**: https://console.aws.amazon.com
- **MongoDB Atlas**: https://cloud.mongodb.com
- **ECR**: https://console.aws.amazon.com/ecr
- **EKS**: https://console.aws.amazon.com/eks
- **Cost Explorer**: https://console.aws.amazon.com/cost-management

## Environment Variables

```bash
# Export common variables
export AWS_REGION=us-east-1
export EKS_CLUSTER_NAME=mern-amazona-eks
export ECR_REGISTRY=$(terraform output -raw ecr_repository_url | cut -d'/' -f1)
export ECR_REPOSITORY=mern-amazona
export APP_URL=$(kubectl get svc mern-amazona-service -n mern-amazona -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
```

## Emergency Procedures

```bash
# Application down - quick restart
kubectl rollout restart deployment/mern-amazona -n mern-amazona

# Database connection issues
kubectl delete pod -l app=mern-amazona -n mern-amazona

# Complete reset
kubectl delete namespace mern-amazona
kubectl apply -f k8s/

# Infrastructure issues
cd terraform
terraform destroy
terraform apply
```

## Health Checks

```bash
# Check application health
curl http://$APP_URL/api/products

# Check pod health
kubectl get pods -n mern-amazona

# Check node health
kubectl get nodes

# Check all resources
kubectl get all -n mern-amazona
```

## Performance Tuning

```bash
# Increase replicas
kubectl scale deployment mern-amazona -n mern-amazona --replicas=5

# Update resource limits
kubectl edit deployment mern-amazona -n mern-amazona

# Check HPA metrics
kubectl describe hpa mern-amazona-hpa -n mern-amazona
```

## Cleanup

```bash
# Delete application
kubectl delete namespace mern-amazona

# Delete infrastructure
cd terraform
terraform destroy

# Delete ECR images
aws ecr batch-delete-image \
  --repository-name mern-amazona \
  --image-ids imageTag=latest

# Delete GitLab runner
sudo gitlab-runner unregister --all-runners
```

## Tips

- Always test in staging first
- Use `kubectl apply` instead of `create`
- Monitor costs daily
- Keep secrets in GitLab variables
- Use `--dry-run=client` to test kubectl commands
- Enable auto-scaling for production
- Regular backups of MongoDB
- Update dependencies weekly
- Review security scans
- Document all changes

## Support

- Documentation: See DEPLOYMENT.md
- Troubleshooting: See TROUBLESHOOTING.md
- Cost Optimization: See COST_OPTIMIZATION.md
- GitLab Variables: See GITLAB_VARIABLES.md
