variable "cloudflare_api_token" {
  description = "Cloudflare API token with DNS edit permissions"
  type        = string
  sensitive   = true
}

variable "zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}

variable "certificate_verification_records" {
  description = "Certificate verification DNS records"
  type        = map(object({
    name  = string
    value = string
    type  = string
  }))
  default     = {}
}

variable "domain_routing_records" {
  description = "Domain routing DNS records"
  type        = list(object({
    domain = string
    name   = string
    value  = string
    type   = string
    branch = string
  }))
  default     = []
}

variable "certificate_verification_ttl" {
  description = "TTL for certificate verification records (in seconds, 1 for automatic)"
  type        = number
  default     = 1
}

variable "domain_routing_ttl" {
  description = "TTL for domain routing records (in seconds, 1 for automatic)"
  type        = number
  default     = 1
}

variable "domain_routing_proxied" {
  description = "Whether to proxy domain routing records through Cloudflare"
  type        = bool
  default     = true
}