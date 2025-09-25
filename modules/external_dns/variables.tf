################################################################################
# External DNS Variables
################################################################################

variable "helm_chart_name" {
  description = "Name of the Helm release"
  type        = string
  default     = "external-dns"
}

variable "helm_chart_repo" {
  description = "Helm chart repository URL"
  type        = string
  default     = "https://kubernetes-sigs.github.io/external-dns/"
}

variable "helm_chart_release_name" {
  description = "Name of the Helm chart"
  type        = string
  default     = "external-dns"
}

variable "namespace" {
  description = "Kubernetes namespace to deploy external-dns"
  type        = string
  default     = "external-dns"
}

variable "create_namespace" {
  description = "Create the namespace if it doesn't exist"
  type        = bool
  default     = true
}

variable "cluster_name" {
  description = "Name of the EKS cluster (used as txtOwnerId)"
  type        = string
}

variable "cloudflare_api_token" {
  description = "Cloudflare API token for DNS management"
  type        = string
  sensitive   = true
}

variable "domain_filters" {
  description = "List of domains to manage DNS records for"
  type        = list(string)
  default     = ["phynd.games"]
}

variable "versions" {
  description = "Version of the Helm chart"
  type        = string
  default     = "1.19.0"
}