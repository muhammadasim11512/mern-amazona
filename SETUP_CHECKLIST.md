# Complete Setup Checklist

## Pre-Deployment Checklist

### 1. Prerequisites Installation
- [ ] Install AWS CLI: `aws --version`
- [ ] Install Terraform: `terraform --version`
- [ ] Install kubectl: `kubectl version --client`
- [ ] Install Docker: `docker --version`
- [ ] Install Git: `git --version`

### 2. AWS Account Setup
- [ ] Create AWS account
- [ ] Configure AWS CLI: `aws configure`
- [ ] Verify credentials: `aws sts get-caller-identity`
- [ ] Check region: `echo $AWS_DEFAULT_REGION`

### 3. GitLab Setup
- [ ] Create GitLab account (or use self-hosted)
- [ ] Create new project: mern-amazona
- [ ] Get project URL
- [ ] Generate access token (Settings > Access Tokens)

### 4. MongoDB Atlas Setup
- [ ] Create MongoDB Atlas account
- [ ] Create free M0 cluster
- [ ] Create database user
- [ ] Whitelist IP: 0.0.0.0/0
- [ ] Get connection string
- [ ] Test connection: `mongosh "connection-string"`

### 5. Third-Party Services (Optional)
- [ ] PayPal Developer account
- [ ] Google Cloud Console (Maps API)
- [ ] Cloudinary account
- [ ] Mailgun account

## Infrastructure Deployment

### 6. Terraform State Setup
- [ ] Navigate to terraform directory: `cd terraform`
- [ ] Copy example vars: `cp terraform.tfvars.example terraform.tfvars`
- [ ] Edit terraform.tfvars with your values
- [ ] Comment out backend block in main.tf
- [ ] Initialize Terraform: `terraform init`
- [ ] Create S3 bucket: `terraform apply -target=aws_s3_bucket.terraform_state`
- [ ] Uncomment backend block
- [ ] Re-initialize: `terraform init -migrate-state`

### 7. Deploy Infrastructure
- [ ] Review plan: `terraform plan`
- [ ] Apply infrastructure: `terraform apply`
- [ ] Wait for completion (~15-20 minutes)
- [ ] Save outputs: `terraform output -json > ../outputs.json`
- [ ] Verify EKS cluster: `aws eks list-clusters`

### 8. Configure kubectl
- [ ] Update kubeconfig: `aws eks update-kubeconfig --region us-east-1 --name mern-amazona-eks`
- [ ] Verify connection: `kubectl get nodes`
- [ ] Check cluster info: `kubectl cluster-info`

## GitLab Configuration

### 9. Get Terraform Outputs
```bash
cd terraform
export ECR_URL=$(terraform output -raw ecr_repository_url)
export AWS_KEY=$(terraform output -raw gitlab_ci_access_key_id)
export AWS_SECRET=$(terraform output -raw gitlab_ci_secret_access_key)
echo "ECR_URL: $ECR_URL"
echo "AWS_KEY: $AWS_KEY"
echo "AWS_SECRET: $AWS_SECRET"
```

### 10. Configure GitLab Variables
Go to: GitLab Project > Settings > CI/CD > Variables

#### AWS Variables
- [ ] AWS_ACCESS_KEY_ID (from terraform output)
- [ ] AWS_SECRET_ACCESS_KEY (from terraform output)
- [ ] AWS_REGION = us-east-1
- [ ] ECR_REGISTRY (first part of ECR URL)
- [ ] ECR_REPOSITORY = mern-amazona
- [ ] EKS_CLUSTER_NAME = mern-amazona-eks

#### Application Variables
- [ ] MONGODB_URI (from MongoDB Atlas)
- [ ] JWT_SECRET (generate: `openssl rand -base64 32`)
- [ ] PAYPAL_CLIENT_ID (from PayPal Developer)
- [ ] GOOGLE_API_KEY (from Google Cloud Console)
- [ ] CLOUDINARY_CLOUD_NAME (from Cloudinary)
- [ ] CLOUDINARY_API_KEY (from Cloudinary)
- [ ] CLOUDINARY_API_SECRET (from Cloudinary)
- [ ] MAILGUN_API_KEY (from Mailgun)
- [ ] MAILGUN_DOMAIN (from Mailgun)

### 11. GitLab Runner Setup (if self-hosted)
- [ ] Launch t3.micro EC2 instance
- [ ] SSH into instance
- [ ] Install GitLab Runner
- [ ] Register runner with Docker executor
- [ ] Verify runner: `sudo gitlab-runner verify`

## Application Deployment

### 12. Prepare Code
- [ ] Clone repository locally
- [ ] Review Dockerfile
- [ ] Review .gitlab-ci.yml
- [ ] Review k8s/ manifests
- [ ] Update any hardcoded values

### 13. Push to GitLab
```bash
cd /home/muhammad/circle-ci-project/mern-amazona
git remote add gitlab https://gitlab.com/YOUR_USERNAME/mern-amazona.git
git add .
git commit -m "Initial commit with CI/CD"
git push gitlab main
```

### 14. Monitor Pipeline
- [ ] Go to GitLab > CI/CD > Pipelines
- [ ] Watch build stage (creates Docker image)
- [ ] Watch security stage (Trivy scan)
- [ ] Watch push stage (ECR upload)
- [ ] Watch deploy stage (EKS deployment)
- [ ] Check for any errors

### 15. Verify Deployment
```bash
# Check pods
kubectl get pods -n mern-amazona

# Check service
kubectl get svc -n mern-amazona

# Get LoadBalancer URL
export APP_URL=$(kubectl get svc mern-amazona-service -n mern-amazona -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
echo "Application URL: http://$APP_URL"

# Check logs
kubectl logs -f deployment/mern-amazona -n mern-amazona
```

### 16. Seed Database
```bash
# Seed initial data
curl http://$APP_URL/api/seed

# Verify response (should return admin credentials)
```

### 17. Test Application
- [ ] Open browser: `http://$APP_URL`
- [ ] Verify homepage loads
- [ ] Check products display
- [ ] Test user registration
- [ ] Test user login
- [ ] Test add to cart
- [ ] Test checkout flow
- [ ] Test admin panel

## Post-Deployment

### 18. Security Verification
- [ ] Review Trivy scan report in GitLab
- [ ] Check no secrets in code: `git secrets --scan`
- [ ] Verify pods run as non-root: `kubectl get pod <pod> -n mern-amazona -o yaml | grep runAsUser`
- [ ] Check network policies: `kubectl get networkpolicy -n mern-amazona`
- [ ] Verify resource limits: `kubectl describe deployment mern-amazona -n mern-amazona`

### 19. Monitoring Setup
- [ ] Check HPA status: `kubectl get hpa -n mern-amazona`
- [ ] Verify auto-scaling works
- [ ] Set up AWS CloudWatch alarms
- [ ] Configure AWS Budgets for cost alerts
- [ ] Enable Cost Explorer

### 20. Backup Configuration
- [ ] Verify MongoDB Atlas backups enabled
- [ ] Check S3 versioning for Terraform state
- [ ] Document recovery procedures
- [ ] Test rollback: `kubectl rollout undo deployment/mern-amazona -n mern-amazona`

### 21. Documentation
- [ ] Update README with your specific details
- [ ] Document custom configurations
- [ ] Create runbook for operations team
- [ ] Document emergency procedures
- [ ] Share access credentials securely

### 22. Performance Testing
- [ ] Load test application
- [ ] Monitor resource usage: `kubectl top pods -n mern-amazona`
- [ ] Verify HPA scales up under load
- [ ] Check response times
- [ ] Optimize if needed

### 23. Cost Optimization
- [ ] Review AWS Cost Explorer
- [ ] Verify spot instances are running
- [ ] Check ECR image count (should be ≤10)
- [ ] Review data transfer costs
- [ ] Set up cost alerts

## Maintenance Checklist

### Daily
- [ ] Check application health
- [ ] Review error logs
- [ ] Monitor costs

### Weekly
- [ ] Review security scan reports
- [ ] Check for dependency updates
- [ ] Review resource usage
- [ ] Check backup status

### Monthly
- [ ] Update dependencies: `npm audit fix`
- [ ] Review and optimize costs
- [ ] Update documentation
- [ ] Review access logs

### Quarterly
- [ ] Infrastructure audit
- [ ] Security review
- [ ] Performance optimization
- [ ] Disaster recovery test

## Troubleshooting Checklist

### If Pipeline Fails
- [ ] Check GitLab runner status
- [ ] Verify GitLab variables are set
- [ ] Review pipeline logs
- [ ] Check AWS credentials
- [ ] Verify ECR repository exists

### If Pods Don't Start
- [ ] Check pod status: `kubectl describe pod <pod> -n mern-amazona`
- [ ] Review logs: `kubectl logs <pod> -n mern-amazona`
- [ ] Verify secrets: `kubectl get secret app-secrets -n mern-amazona`
- [ ] Check MongoDB connection
- [ ] Verify image exists in ECR

### If Application Not Accessible
- [ ] Check LoadBalancer: `kubectl get svc -n mern-amazona`
- [ ] Verify security groups
- [ ] Check pod health
- [ ] Review network policies
- [ ] Test from within cluster: `kubectl port-forward`

## Success Criteria

✅ Infrastructure deployed successfully
✅ GitLab pipeline runs without errors
✅ Trivy scan passes (no critical vulnerabilities)
✅ Pods are running and healthy
✅ LoadBalancer has external IP
✅ Application accessible via browser
✅ Database seeded successfully
✅ All features working (login, cart, checkout)
✅ Auto-scaling configured
✅ Monitoring enabled
✅ Backups configured
✅ Documentation complete

## Estimated Time

- Prerequisites: 30 minutes
- Infrastructure deployment: 30 minutes
- GitLab configuration: 15 minutes
- Application deployment: 20 minutes
- Testing and verification: 30 minutes
- **Total: ~2 hours**

## Support Resources

- **Documentation**: See DEPLOYMENT.md
- **Troubleshooting**: See TROUBLESHOOTING.md
- **Quick Reference**: See QUICK_REFERENCE.md
- **Cost Optimization**: See COST_OPTIMIZATION.md
- **Project Structure**: See PROJECT_STRUCTURE.md

## Next Steps After Deployment

1. Set up custom domain with Route53
2. Configure SSL/TLS with cert-manager
3. Implement monitoring with Prometheus
4. Set up centralized logging with ELK
5. Configure alerting with CloudWatch
6. Implement blue-green deployments
7. Add staging environment
8. Set up automated backups
9. Configure disaster recovery
10. Implement security scanning in pre-commit hooks

## Cleanup (When Done)

```bash
# Delete Kubernetes resources
kubectl delete namespace mern-amazona

# Destroy infrastructure
cd terraform
terraform destroy

# Confirm deletion
aws eks list-clusters
aws ecr describe-repositories
```

---

**Note**: Keep this checklist updated as you make changes to your infrastructure or deployment process.
