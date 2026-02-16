variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "mern-amazona"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "mern-amazona-eks"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "production"
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "tags" {
  description = "Tags"
  type        = map(string)
  default = {
    Project     = "mern-amazona"
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
