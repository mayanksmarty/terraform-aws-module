################################################################################
# External DNS Outputs
################################################################################

output "helm_release_name" {
  description = "Name of the external-dns Helm release"
  value       = helm_release.external_dns.name
}

output "helm_release_namespace" {
  description = "Namespace of the external-dns Helm release"
  value       = helm_release.external_dns.namespace
}

output "helm_release_status" {
  description = "Status of the external-dns Helm release"
  value       = helm_release.external_dns.status
}