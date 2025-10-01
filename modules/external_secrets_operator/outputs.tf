################################################################################
# External Secrets Operator Module Outputs
################################################################################

# output "eso_namespace" {
#   description = "External Secrets Operator namespace"
#   value       = kubernetes_namespace.eso.metadata[0].name
# }

output "eso_service_account_name" {
  description = "External Secrets Operator service account name"
  value       = kubernetes_service_account.external_secrets_operator.metadata[0].name
}

output "eso_iam_role_arn" {
  description = "External Secrets Operator IAM role ARN"
  value       = aws_iam_role.eso.arn
}

# output "cluster_secret_store_name" {
#   description = "ClusterSecretStore name"
#   value       = kubectl_manifest.cluster_secret_store.manifest.metadata.name
# }