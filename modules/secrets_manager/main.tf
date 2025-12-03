################################################################################
# AWS Secrets Manager Module
################################################################################

resource "aws_secretsmanager_secret" "service_credentials" {
  for_each = var.services

  name        = "${var.environment}/${each.key}"
  description = "Service credentials for ${each.key} in ${var.environment} environment"
  
  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}/${each.key}"
      "Service"     = each.key
    }
  )
}

resource "aws_secretsmanager_secret_version" "service_credentials" {
  for_each = var.services

  secret_id = aws_secretsmanager_secret.service_credentials[each.key].id
  
  secret_string = jsonencode(merge(
    # Database credentials (only if provided)
    each.value.database_config != null ? {
      APP_DATABASE__USER     = each.value.database_config.username
      APP_DATABASE__PASSWORD = each.value.database_config.password
      APP_DATABASE__NAME     = each.value.database_config.db_name
      APP_DATABASE__PORT     = tostring(each.value.database_config.port)
      APP_DATABASE__HOST     = split(":", each.value.database_config.endpoint)[0]
    } : {},
    
    # Redis configuration (only if provided)
    each.value.redis_config != null ? {
      APP_REDIS_DATABASE_URL = each.value.redis_config.redis_url
    } : {},
    
    # Kafka configuration (only if provided)
    each.value.kafka_config != null ? {
      APP_KAFKA__BROKER_URL = split(",", each.value.kafka_config.broker_url)[0]
    } : {},
    
    # Bucket configuration (only if provided)
    each.value.bucket_config != null ? {
      AWS_BUCKET_NAME = each.value.bucket_config.bucket_name
      APP_AWS__BUCKET = each.value.bucket_config.bucket_name
    } : {},

    # Additional environment variables (only if provided)
    each.value.additional_env_vars != null ? each.value.additional_env_vars : {}
  ))

  depends_on = [aws_secretsmanager_secret.service_credentials]
}