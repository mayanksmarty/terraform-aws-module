################################################################################
# Secrets Reloader Outputs
################################################################################

output "helm_release_name" {
  description = "Name of the reloader Helm release"
  value       = helm_release.secrets_reloader.name
}

output "helm_release_namespace" {
  description = "Namespace of the reloader Helm release"
  value       = helm_release.secrets_reloader.namespace
}

output "helm_release_version" {
  description = "Version of the reloader Helm release"
  value       = helm_release.secrets_reloader.version
}

output "helm_release_status" {
  description = "Status of the reloader Helm release"
  value       = helm_release.secrets_reloader.status
}