# Backend API records
provider "cloudflare" {
  api_token = var.cloudflare_api_token
}
resource "cloudflare_record" "backend_api" {
  for_each = var.backend_api_records

  zone_id = var.zone_id
  name    = each.value.name
  content = var.load_balancer_hostname
  type    = "CNAME"
  ttl     = var.backend_api_ttl
  proxied = var.backend_api_proxied
}



output "backend_api_records" {
  description = "The created backend API DNS records"
  value = {
    for k, v in cloudflare_record.backend_api : k => {
      name    = v.name
      value   = v.content
      type    = v.type
      proxied = v.proxied
    }
  }
}
