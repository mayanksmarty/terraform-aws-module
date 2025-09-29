variable "applications" {
  description = "Map of applications with their configurations"
  type = map(object({
    repository_uri   = string
    deployment_name  = string
    namespace        = string
    repository_id   = string 
  }))
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "source_repo_branch" {
  description = "Source repository branch"
  type        = string
  default     = "friday"
}

variable "s3_bucket_name" {
  description = "S3 bucket name for CodePipeline artifacts"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for CodeBuild project"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for CodeBuild project"
  type        = list(string)
}

# variable "security_group_ids" {
#   description = "List of security group IDs for CodeBuild project (optional - will use created security group if not provided)"
#   type        = list(string)
#   default     = []
# }
