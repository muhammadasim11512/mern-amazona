# Cost Optimization Guide

## Current Setup Cost Breakdown (Monthly)

| Service | Configuration | Estimated Cost |
|---------|--------------|----------------|
| EKS Control Plane | 1 cluster | $73.00 |
| EC2 Spot Instances | 2x t3.small | $15-20 |
| NAT Gateway | 1 gateway | $32.00 |
| Application Load Balancer | 1 ALB | $16.00 |
| ECR Storage | ~5GB | $0.50 |
| Data Transfer | ~50GB | $5.00 |
| **Total** | | **~$141-146** |

## Further Cost Reduction Strategies

### 1. Use Fargate Spot (Serverless)
Replace EC2 nodes with Fargate Spot for even lower costs:
```hcl
# In terraform/main.tf, replace eks_managed_node_groups with:
fargate_profiles = {
  default = {
    name = "default"
    selectors = [
      {
        namespace = "mern-amazona"
      }
    ]
  }
}
```
**Savings**: ~$10-15/month

### 2. Use AWS App Runner (Simplest)
For small applications, consider AWS App Runner:
- No cluster management
- Pay per use
- Auto-scaling
**Cost**: ~$25-50/month for low traffic

### 3. Schedule Cluster Downtime
Stop cluster during non-business hours:
```bash
# Add to crontab
0 22 * * * aws eks update-nodegroup-config --cluster-name mern-amazona-eks --nodegroup-name spot --scaling-config minSize=0,maxSize=0,desiredSize=0
0 8 * * * aws eks update-nodegroup-config --cluster-name mern-amazona-eks --nodegroup-name spot --scaling-config minSize=1,maxSize=3,desiredSize=2
```
**Savings**: ~40% on compute costs

### 4. Use Reserved Instances
For production workloads, commit to 1-year reserved instances:
**Savings**: ~30-40% on compute costs

### 5. Optimize Container Images
Current optimizations:
- ✅ Multi-stage builds
- ✅ Alpine base images
- ✅ Production dependencies only

Additional optimizations:
```dockerfile
# Use distroless for even smaller images
FROM gcr.io/distroless/nodejs18-debian11
```
**Savings**: Reduced storage and transfer costs

### 6. Use CloudFront CDN
Cache static assets:
```hcl
resource "aws_cloudfront_distribution" "app" {
  # Cache frontend assets
  # Reduce load on EKS
}
```
**Savings**: ~30% on data transfer costs

### 7. Implement Cluster Autoscaler
Already configured with HPA, but add cluster autoscaler:
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/autoscaler/master/cluster-autoscaler/cloudprovider/aws/examples/cluster-autoscaler-autodiscover.yaml
```
**Savings**: Scale to zero during no traffic

### 8. Use S3 for Static Assets
Move images to S3 + CloudFront:
```javascript
// Instead of storing in container
const imageUrl = `https://cdn.yourdomain.com/images/${filename}`;
```
**Savings**: Reduced container size and faster delivery

### 9. Optimize MongoDB
Use MongoDB Atlas free tier (M0):
- 512MB storage
- Shared RAM
- Free forever
**Savings**: $0 vs $57/month for M10

### 10. Use AWS Free Tier Services
- CloudWatch Logs: 5GB free
- ECR: 500MB free
- Data Transfer: 100GB free (first year)

## Minimal Cost Setup (~$80/month)

For absolute minimum cost:

1. **Use Fargate Spot** instead of EC2
2. **Single replica** (no HA)
3. **MongoDB Atlas M0** (free tier)
4. **No NAT Gateway** (use public subnets only)
5. **CloudFront** for static assets
6. **Schedule downtime** for non-business hours

### Ultra-Minimal Setup (~$25/month)

Use AWS App Runner instead of EKS:
```yaml
# apprunner.yaml
version: 1.0
runtime: nodejs18
build:
  commands:
    build:
      - npm install
      - npm run build
run:
  command: node server.js
  network:
    port: 4000
  env:
    - name: NODE_ENV
      value: production
```

Deploy with:
```bash
aws apprunner create-service \
  --service-name mern-amazona \
  --source-configuration file://apprunner.yaml
```

## Cost Monitoring

### Set Up AWS Budgets
```bash
aws budgets create-budget \
  --account-id $(aws sts get-caller-identity --query Account --output text) \
  --budget file://budget.json \
  --notifications-with-subscribers file://notifications.json
```

### Enable Cost Explorer
1. Go to AWS Console > Cost Explorer
2. Enable Cost Explorer
3. Set up daily cost alerts

### Use AWS Cost Anomaly Detection
```bash
aws ce create-anomaly-monitor \
  --anomaly-monitor Name=EKSCostMonitor,MonitorType=DIMENSIONAL \
  --monitor-dimension Key=SERVICE,Values=AmazonEKS
```

## Monthly Cost Checklist

- [ ] Review unused resources
- [ ] Check ECR image count (should be ≤10)
- [ ] Verify HPA is scaling down
- [ ] Review CloudWatch logs retention
- [ ] Check for idle load balancers
- [ ] Review NAT Gateway usage
- [ ] Verify spot instance usage
- [ ] Check data transfer costs

## Cost Comparison

| Setup | Monthly Cost | HA | Auto-Scale | Complexity |
|-------|-------------|-----|-----------|-----------|
| Current (EKS Spot) | $141 | ✓ | ✓ | High |
| Fargate Spot | $130 | ✓ | ✓ | Medium |
| App Runner | $25-50 | ✓ | ✓ | Low |
| EC2 + Docker | $15 | ✗ | ✗ | Medium |
| Lightsail | $10 | ✗ | ✗ | Low |

## Recommendation

For **production** with high availability: Current setup ($141/month)
For **small production**: Fargate Spot ($130/month)
For **development/staging**: App Runner ($25-50/month)
For **personal projects**: Lightsail ($10/month)

## Free Tier Alternatives

For learning/testing:
1. **Render.com**: Free tier available
2. **Railway.app**: $5/month
3. **Fly.io**: Free tier available
4. **Heroku**: $7/month (Eco dyno)
5. **DigitalOcean App Platform**: $5/month

## Questions?

Calculate your specific costs: https://calculator.aws
