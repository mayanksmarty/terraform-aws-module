variable "applications" {
  description = "Map of applications with their configurations"
  type = map(object({
    repository_id   = string 
  }))
}

variable "project_name" {
  description = "Unique name for this project"
  type        = string
}

variable "source_repo_branch" {
  description = "Default branch in the Source repo for which CodePipeline needs to be configured"
  type        = string
  default     = "main"
}

variable "s3_bucket_name" {
  description = "S3 bucket name to be used for storing the artifacts"
  type        = string
}



variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}