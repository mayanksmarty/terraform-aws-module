variable "helm_chart_name" {
  type        = string
  default     = "metrics-server"
  description = "AWS  Metrics server Controller Helm chart name."
}

variable "helm_chart_release_name" {
  type        = string
  default     = "metrics-server"
  description = "AWS AWS  Metrics server  Controller Helm chart release name."
}

variable "metrics_server_namespace" {
  description = "metrics-server install namespace"
  type        = string
  default     = "kube-system"
}

variable "metrics_server_helm_repo" {
  description = "metrics-server helm repository"
  type        = string
  default     = "https://kubernetes-sigs.github.io/metrics-server"
}


variable "metrics_server_settings" {
  description = "metrics-server base settings"
  type        = map(any)
  default     = {
    "metrics.enabled"                         = "true"
    "args[0]"                                 = "--kubelet-insecure-tls"
    "args[1]"                                 = "--kubelet-preferred-address-types=InternalIP"
}
}