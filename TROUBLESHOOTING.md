# Troubleshooting Guide

## Common Issues and Solutions

### 1. Pipeline Fails at Build Stage

**Error**: `docker: command not found`
```bash
# Solution: Ensure GitLab runner has Docker executor
sudo gitlab-runner verify
sudo gitlab-runner restart
```

**Error**: `Cannot connect to Docker daemon`
```bash
# Solution: Enable privileged mode in runner config
sudo nano /etc/gitlab-runner/config.toml
# Add: privileged = true
```

### 2. Trivy Security Scan Fails

**Error**: `CRITICAL vulnerabilities found`
```bash
# Solution 1: Update base image
# In Dockerfile, change:
FROM node:18-alpine  # to latest version

# Solution 2: Allow critical vulnerabilities temporarily
# In .gitlab-ci.yml, change:
trivy image --exit-code 0 --severity CRITICAL  # instead of exit-code 1
```

**Error**: `Trivy database download failed`
```bash
# Solution: Check internet connectivity or use offline mode
trivy image --skip-update $IMAGE_NAME
```

### 3. ECR Push Fails

**Error**: `denied: User is not authorized`
```bash
# Solution: Verify AWS credentials in GitLab variables
# Check IAM policy has ECR permissions
aws ecr get-login-password --region us-east-1
```

**Error**: `repository does not exist`
```bash
# Solution: Create ECR repository
aws ecr create-repository --repository-name mern-amazona --region us-east-1
```

### 4. EKS Deployment Fails

**Error**: `error: You must be logged in to the server (Unauthorized)`
```bash
# Solution: Update kubeconfig
aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks

# Verify
kubectl get nodes
```

**Error**: `ImagePullBackOff`
```bash
# Solution: Check ECR permissions
kubectl describe pod <pod-name> -n mern-amazona

# Create ECR pull secret if needed
kubectl create secret docker-registry ecr-secret \
  --docker-server=$ECR_REGISTRY \
  --docker-username=AWS \
  --docker-password=$(aws ecr get-login-password --region us-east-1) \
  -n mern-amazona
```

### 5. Pods CrashLoopBackOff

**Error**: `CrashLoopBackOff`
```bash
# Check logs
kubectl logs <pod-name> -n mern-amazona

# Common causes:
# 1. MongoDB connection failed
kubectl get secret app-secrets -n mern-amazona -o yaml
# Verify MONGODB_URI is correct

# 2. Missing environment variables
kubectl describe pod <pod-name> -n mern-amazona

# 3. Port already in use
# Check deployment.yaml port configuration
```

### 6. MongoDB Connection Issues

**Error**: `MongoNetworkError: failed to connect`
```bash
# Solution 1: Check MongoDB Atlas IP whitelist
# Add 0.0.0.0/0 in Network Access

# Solution 2: Verify connection string
echo $MONGODB_URI | base64 -d

# Solution 3: Test connection from pod
kubectl run -it --rm debug --image=mongo:6 --restart=Never -- \
  mongosh "$MONGODB_URI"
```

### 7. LoadBalancer Not Getting External IP

**Error**: `<pending>` for EXTERNAL-IP
```bash
# Check service
kubectl describe svc mern-amazona-service -n mern-amazona

# Common causes:
# 1. AWS LoadBalancer Controller not installed
kubectl get pods -n kube-system | grep aws-load-balancer

# 2. Insufficient permissions
# Check EKS node IAM role has LoadBalancer permissions

# 3. Wait longer (can take 2-5 minutes)
kubectl get svc -n mern-amazona -w
```

### 8. High Memory Usage

**Error**: `OOMKilled`
```bash
# Check resource usage
kubectl top pods -n mern-amazona

# Solution: Increase memory limits
# In k8s/deployment.yaml:
resources:
  limits:
    memory: "1Gi"  # Increase from 512Mi
```

### 9. Terraform Errors

**Error**: `Error: error creating EKS Cluster: ResourceInUseException`
```bash
# Solution: Cluster already exists
terraform import module.eks.aws_eks_cluster.this mern-amazona-eks
```

**Error**: `Error: error creating S3 bucket: BucketAlreadyExists`
```bash
# Solution: Use unique bucket name
# In terraform/main.tf, change:
bucket = "mern-amazona-terraform-state-${random_id.suffix.hex}"
```

**Error**: `Error: error creating VPC: VpcLimitExceeded`
```bash
# Solution: Delete unused VPCs
aws ec2 describe-vpcs --query 'Vpcs[?Tags==null]'
aws ec2 delete-vpc --vpc-id vpc-xxxxx
```

### 10. GitLab Runner Issues

**Error**: `This job is stuck because the project doesn't have any runners`
```bash
# Solution: Register a runner
sudo gitlab-runner register \
  --url https://gitlab.com/ \
  --registration-token YOUR_TOKEN \
  --executor docker \
  --docker-image docker:24-dind \
  --tag-list docker
```

**Error**: `ERROR: Job failed: exit code 1`
```bash
# Check runner logs
sudo gitlab-runner verify
sudo journalctl -u gitlab-runner -f
```

## Debugging Commands

### Check Cluster Health
```bash
kubectl get nodes
kubectl get pods --all-namespaces
kubectl cluster-info
```

### Check Application Status
```bash
kubectl get all -n mern-amazona
kubectl describe deployment mern-amazona -n mern-amazona
kubectl logs -f deployment/mern-amazona -n mern-amazona
```

### Check Events
```bash
kubectl get events -n mern-amazona --sort-by='.lastTimestamp'
```

### Check Resource Usage
```bash
kubectl top nodes
kubectl top pods -n mern-amazona
```

### Check Secrets
```bash
kubectl get secrets -n mern-amazona
kubectl describe secret app-secrets -n mern-amazona
```

### Check HPA
```bash
kubectl get hpa -n mern-amazona
kubectl describe hpa mern-amazona-hpa -n mern-amazona
```

### Check Service
```bash
kubectl get svc -n mern-amazona
kubectl describe svc mern-amazona-service -n mern-amazona
```

### Port Forward for Testing
```bash
kubectl port-forward svc/mern-amazona-service 8080:80 -n mern-amazona
# Access at http://localhost:8080
```

### Execute Commands in Pod
```bash
kubectl exec -it <pod-name> -n mern-amazona -- /bin/sh
# Inside pod:
env | grep MONGODB
curl localhost:4000/api/products
```

## Performance Issues

### Slow Response Times
```bash
# Check pod resources
kubectl top pods -n mern-amazona

# Check HPA scaling
kubectl get hpa -n mern-amazona

# Increase replicas manually
kubectl scale deployment mern-amazona -n mern-amazona --replicas=3
```

### Database Slow Queries
```bash
# Check MongoDB Atlas metrics
# Enable profiling in MongoDB

# Add indexes to frequently queried fields
# In backend/models/*.js, add indexes
```

## Security Issues

### Trivy Scan Failures
```bash
# View detailed report
cat trivy-report.json | jq '.Results[].Vulnerabilities[] | select(.Severity=="CRITICAL")'

# Update dependencies
cd backend && npm audit fix
cd frontend && npm audit fix
```

### Exposed Secrets
```bash
# Check for secrets in code
git secrets --scan

# Rotate compromised secrets
kubectl delete secret app-secrets -n mern-amazona
# Recreate with new values
```

## Network Issues

### Cannot Access Application
```bash
# Check LoadBalancer
kubectl get svc mern-amazona-service -n mern-amazona

# Check security groups
aws ec2 describe-security-groups --filters "Name=tag:kubernetes.io/cluster/mern-amazona-eks,Values=owned"

# Check network policy
kubectl get networkpolicy -n mern-amazona
```

### DNS Resolution Issues
```bash
# Check CoreDNS
kubectl get pods -n kube-system | grep coredns

# Test DNS from pod
kubectl run -it --rm debug --image=busybox --restart=Never -- nslookup kubernetes.default
```

## Cost Issues

### Unexpected High Costs
```bash
# Check running resources
aws ec2 describe-instances --filters "Name=tag:kubernetes.io/cluster/mern-amazona-eks,Values=owned"

# Check NAT Gateway usage
aws ec2 describe-nat-gateways

# Check LoadBalancers
aws elbv2 describe-load-balancers

# Review Cost Explorer
# AWS Console > Cost Explorer
```

## Recovery Procedures

### Rollback Deployment
```bash
# View rollout history
kubectl rollout history deployment/mern-amazona -n mern-amazona

# Rollback to previous version
kubectl rollout undo deployment/mern-amazona -n mern-amazona

# Rollback to specific revision
kubectl rollout undo deployment/mern-amazona -n mern-amazona --to-revision=2
```

### Restore from Backup
```bash
# MongoDB Atlas automatic backups
# Go to Atlas Console > Clusters > Backup

# Restore to new cluster
# Update MONGODB_URI in GitLab variables
```

### Complete Cluster Reset
```bash
# Delete all resources
kubectl delete namespace mern-amazona

# Redeploy
kubectl apply -f k8s/
```

## Getting Help

### Collect Diagnostic Information
```bash
# Create diagnostic bundle
kubectl cluster-info dump --output-directory=/tmp/cluster-dump

# Get all logs
kubectl logs --all-containers=true --prefix=true -n mern-amazona > /tmp/app-logs.txt

# Get events
kubectl get events --all-namespaces --sort-by='.lastTimestamp' > /tmp/events.txt
```

### Enable Debug Logging
```bash
# In k8s/deployment.yaml, add:
env:
- name: DEBUG
  value: "*"
- name: NODE_ENV
  value: "development"
```

### Contact Support
- AWS Support: https://console.aws.amazon.com/support
- GitLab Support: https://about.gitlab.com/support
- MongoDB Atlas Support: https://support.mongodb.com

## Preventive Measures

1. **Regular Backups**: Enable MongoDB Atlas automated backups
2. **Monitoring**: Set up CloudWatch alarms
3. **Cost Alerts**: Configure AWS Budgets
4. **Security Scanning**: Keep Trivy updated
5. **Dependency Updates**: Run `npm audit` weekly
6. **Resource Limits**: Always set resource limits
7. **Health Checks**: Configure liveness/readiness probes
8. **Logging**: Centralize logs with CloudWatch
9. **Documentation**: Keep runbooks updated
10. **Testing**: Test in staging before production

## Emergency Contacts

- On-call Engineer: [Your contact]
- AWS Account Owner: [Contact]
- Database Admin: [Contact]
- Security Team: [Contact]
