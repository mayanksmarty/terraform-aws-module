variable "helm_chart_name" {
  type        = string
  default     = "fluent-bit"
  description = "AWS  Metrics server Controller Helm chart name."
}

variable "helm_chart_release_name" {
  type        = string
  default     = "fluent-bit"
  description = "AWS AWS  Metrics server  Controller Helm chart release name."
}

variable "namespace" {
  description = "Kubernetes namespace to deploy fluent-bit"
  type        = string
  default     = "amazon-cloudwatch"
}

variable "log_retention_days" {
  description = "If set to a number greater than zero, and newly create log group's retention policy is set to this many days. Valid values are: [0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653]"
  type        = number
  default     = 7
  validation {
    condition     = contains([0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653], var.log_retention_days)
    error_message = "Invalid value for log_retention days '${var.log_retention_days}'. Valid values are: [0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653]"
  }
}

variable "cluster_name" {
  type        = string
  description = "The name of the cluster."
}

variable "aws_region" {
  type        = string
  description = "AWS region where secrets are stored."
}

variable "cluster_identity_oidc_issuer_arn" {
  type        = string
  description = "The OIDC Identity issuer ARN for the cluster that can be used to associate IAM roles with a service account."
}

variable "cluster_identity_oidc_issuer" {
  type        = string
  description = "The OIDC Identity issuer for the cluster."
}