################################################################################
# Secrets Reloader Variables
################################################################################

variable "helm_chart_name" {
  description = "Name of the Helm release"
  type        = string
  default     = "secrets-reloader"
}

variable "helm_chart_repo" {
  description = "Helm chart repository URL"
  type        = string
  default     = "https://stakater.github.io/stakater-charts"
}

variable "helm_chart_release_name" {
  description = "Name of the Helm chart"
  type        = string
  default     = "secrets-reloader"
}

variable "namespace" {
  description = "Kubernetes namespace to deploy reloader"
  type        = string
  default     = "secrets-reloader"
}

variable "create_namespace" {
  description = "Create the namespace if it doesn't exist"
  type        = bool
  default     = true
}

variable "chart_version" {
  description = "Version of the reloader Helm chart"
  type        = string
  default     = "1.4.8"
}

# variable "environment" {
#   description = "Environment name (e.g., dev, staging, prod)"
#   type        = string
# }

# variable "project_name" {
#   description = "Name of the project"
#   type        = string
# }

# variable "cluster_name" {
#   description = "Name of the EKS cluster"
#   type        = string
# }

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}