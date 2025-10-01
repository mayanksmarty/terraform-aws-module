variable "cloudflare_api_token" {
  description = "Cloudflare API token with DNS edit permissions"
  type        = string
  sensitive   = true
}

variable "zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}

variable "backend_api_records" {
  description = "Backend API DNS records"
  type = map(object({
    name = string
  }))
  default = {}
}

variable "load_balancer_hostname" {
  description = "Load balancer hostname from nginx ingress"
  type        = string
}

variable "backend_api_ttl" {
  description = "TTL for backend API records (in seconds, 1 for automatic)"
  type        = number
  default     = 1
}

variable "backend_api_proxied" {
  description = "Whether to proxy backend API records through Cloudflare"
  type        = bool
  default     = false
}
