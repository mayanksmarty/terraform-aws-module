################################################################################
# MSK Kafka Outputs
################################################################################

# Simple broker URL for application configuration (plaintext only)
output "broker_url" {
  description = "Kafka broker URL for application configuration (plaintext)"
  value       = try(aws_msk_cluster.default[0].bootstrap_brokers, null)
}

# Kafka configuration for secrets manager
output "kafka_config" {
  description = "Kafka configuration details for secrets manager"
  value = local.enabled ? {
    broker_url = aws_msk_cluster.default[0].bootstrap_brokers
  } : null
}