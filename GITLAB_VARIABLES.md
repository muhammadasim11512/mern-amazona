# GitLab CI/CD Variables Configuration

## Required Variables

Add these variables in GitLab: **Settings > CI/CD > Variables**

Mark all as **Protected** and **Masked** (except URLs)

### AWS Configuration
```
Variable Name              | Value                          | Protected | Masked
---------------------------|--------------------------------|-----------|--------
AWS_ACCESS_KEY_ID          | <from terraform output>        | ✓         | ✓
AWS_SECRET_ACCESS_KEY      | <from terraform output>        | ✓         | ✓
AWS_REGION                 | us-east-1                      | ✓         | ✗
ECR_REGISTRY              | <account>.dkr.ecr.us-east-1... | ✓         | ✗
ECR_REPOSITORY            | mern-amazona                   | ✓         | ✗
EKS_CLUSTER_NAME          | mern-amazona-eks               | ✓         | ✗
```

### Application Secrets
```
Variable Name              | Value                          | Protected | Masked
---------------------------|--------------------------------|-----------|--------
MONGODB_URI               | mongodb+srv://user:pass@...    | ✓         | ✓
JWT_SECRET                | min-32-chars-random-string     | ✓         | ✓
PAYPAL_CLIENT_ID          | your-paypal-client-id          | ✓         | ✓
GOOGLE_API_KEY            | your-google-api-key            | ✓         | ✓
CLOUDINARY_CLOUD_NAME     | your-cloudinary-cloud          | ✓         | ✗
CLOUDINARY_API_KEY        | your-cloudinary-key            | ✓         | ✓
CLOUDINARY_API_SECRET     | your-cloudinary-secret         | ✓         | ✓
MAILGUN_API_KEY           | your-mailgun-key               | ✓         | ✓
MAILGUN_DOMAIN            | your-domain.com                | ✓         | ✗
```

## How to Get Values

### 1. AWS Credentials (from Terraform)
```bash
cd terraform
terraform output gitlab_ci_access_key_id
terraform output gitlab_ci_secret_access_key
terraform output ecr_repository_url
```

### 2. MongoDB URI (MongoDB Atlas)
1. Go to https://cloud.mongodb.com
2. Create free M0 cluster
3. Database Access > Add User
4. Network Access > Add IP: 0.0.0.0/0
5. Connect > Connect your application > Copy connection string
6. Replace <password> with your password

### 3. JWT Secret
```bash
# Generate random secret
openssl rand -base64 32
```

### 4. PayPal Client ID
1. Go to https://developer.paypal.com
2. Create app
3. Copy Client ID

### 5. Google API Key
1. Go to https://console.cloud.google.com
2. Enable Maps JavaScript API
3. Create credentials > API Key

### 6. Cloudinary
1. Go to https://cloudinary.com
2. Sign up for free account
3. Dashboard > Copy Cloud Name, API Key, API Secret

### 7. Mailgun
1. Go to https://www.mailgun.com
2. Sign up for free account
3. Sending > Domains > Copy API Key and Domain

## Quick Setup Script

```bash
# After running terraform apply, run:
cd terraform

# Export values
export AWS_ACCESS_KEY_ID=$(terraform output -raw gitlab_ci_access_key_id)
export AWS_SECRET_ACCESS_KEY=$(terraform output -raw gitlab_ci_secret_access_key)
export ECR_REGISTRY=$(terraform output -raw ecr_repository_url | cut -d'/' -f1)
export ECR_REPOSITORY=$(terraform output -raw ecr_repository_url | cut -d'/' -f2)

echo "AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID"
echo "AWS_SECRET_ACCESS_KEY=$AWS_SECRET_ACCESS_KEY"
echo "ECR_REGISTRY=$ECR_REGISTRY"
echo "ECR_REPOSITORY=$ECR_REPOSITORY"
```

## Verification

After adding all variables, verify in GitLab:
1. Go to **Settings > CI/CD > Variables**
2. Ensure all variables are listed
3. Check Protected and Masked flags
4. Run a test pipeline

## Security Notes

- Never commit secrets to Git
- Use masked variables for sensitive data
- Rotate credentials regularly
- Use protected variables for production
- Enable branch protection on main branch
