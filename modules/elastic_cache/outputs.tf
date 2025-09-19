################################################################################
# ElastiCache Outputs
################################################################################

# Redis URL for application configuration (simple format)
output "redis_url" {
  description = "Redis connection URL for application configuration"
  value = try(
    var.auth_token != null ?
      "redis://default:${var.auth_token}@${aws_elasticache_replication_group.this[0].primary_endpoint_address}:${try(aws_elasticache_replication_group.this[0].port, var.port, 6379)}" :
      "redis://${aws_elasticache_replication_group.this[0].primary_endpoint_address}:${try(aws_elasticache_replication_group.this[0].port, var.port, 6379)}",
    null
  )
  sensitive = true
}

# Redis configuration for secrets manager
output "redis_config" {
  description = "Redis configuration details for secrets manager"
  value = var.create && var.create_replication_group ? {
    redis_url = try(
      var.auth_token != null ?
        "redis://default:${var.auth_token}@${aws_elasticache_replication_group.this[0].primary_endpoint_address}:${try(aws_elasticache_replication_group.this[0].port, var.port, 6379)}" :
        "redis://${aws_elasticache_replication_group.this[0].primary_endpoint_address}:${try(aws_elasticache_replication_group.this[0].port, var.port, 6379)}",
      null
    )
  } : null
  sensitive = true
}