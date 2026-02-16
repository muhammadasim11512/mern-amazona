output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "EKS cluster certificate authority data"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "ecr_backend_repository_url" {
  description = "ECR backend repository URL"
  value       = aws_ecr_repository.backend.repository_url
}

output "ecr_frontend_repository_url" {
  description = "ECR frontend repository URL"
  value       = aws_ecr_repository.frontend.repository_url
}

output "ecr_registry" {
  description = "ECR registry URL"
  value       = split("/", aws_ecr_repository.backend.repository_url)[0]
}

output "gitlab_ci_access_key_id" {
  description = "GitLab CI IAM user access key ID"
  value       = aws_iam_access_key.gitlab_ci.id
  sensitive   = true
}

output "gitlab_ci_secret_access_key" {
  description = "GitLab CI IAM user secret access key"
  value       = aws_iam_access_key.gitlab_ci.secret
  sensitive   = true
}

output "region" {
  description = "AWS region"
  value       = var.aws_region
}
