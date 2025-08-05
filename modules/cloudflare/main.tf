# Cloudflare DNS records module

# terraform {
#   required_providers {
#     cloudflare = {
#       source  = "cloudflare/cloudflare"
#       version = "~> 4.52.0"
#     }
#   }
# }
# Provider configuration
provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

# Certificate verification records
resource "cloudflare_record" "certificate_verification" {
  for_each = var.certificate_verification_records

  zone_id  = var.zone_id
  name     = each.value.name
  content = each.value.value
  type     = each.value.type
  ttl      = var.certificate_verification_ttl
  proxied  = false  # Must be false for certificate verification
}

# Domain routing records
resource "cloudflare_record" "domain_routing" {
  for_each = {
    for idx, record in var.domain_routing_records : 
    "${record.domain}-${record.name}" => record
  }

  zone_id  = var.zone_id
  # If name is @, use the apex domain
  name     = each.value.name == "@" ? "" : each.value.name
  content  = each.value.value
  type     = each.value.type
  ttl      = var.domain_routing_ttl
  proxied  = var.domain_routing_proxied
}

# Output the created records
output "certificate_verification_records" {
  description = "The created certificate verification DNS records"
  value = {
    for k, v in cloudflare_record.certificate_verification : k => {
      name    = v.name
      value   = v.value
      type    = v.type
      proxied = v.proxied
    }
  }
}

output "domain_routing_records" {
  description = "The created domain routing DNS records"
  value = {
    for k, v in cloudflare_record.domain_routing : k => {
      name    = v.name
      value   = v.value
      type    = v.type
      proxied = v.proxied
    }
  }
}