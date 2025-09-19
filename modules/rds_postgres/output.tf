# Output database passwords with their identifiers for AWS Secrets Manager
output "db_passwords" {
  description = "Database passwords with their identifiers for AWS Secrets Manager"
  value = {
    for key, instance in aws_db_instance.rds_postgres :
    instance.db_name => random_password.db_password[key].result
  }
  sensitive = true
}

# Output database connection details for Secrets Manager
output "database_configs" {
  description = "Database connection configurations for each RDS instance"
  value = {
    for key, instance in aws_db_instance.rds_postgres :
    key => {
      username = instance.username
      password = random_password.db_password[key].result
      db_name  = instance.db_name
      port     = instance.port
      endpoint = instance.endpoint
    }
  }
  sensitive = true
}

# Output individual database endpoints
output "db_endpoints" {
  description = "Database endpoints"
  value = {
    for key, instance in aws_db_instance.rds_postgres :
    key => instance.endpoint
  }
}

# Output database ports
output "db_ports" {
  description = "Database ports"
  value = {
    for key, instance in aws_db_instance.rds_postgres :
    key => instance.port
  }
}

# Output database names
output "db_names" {
  description = "Database names"
  value = {
    for key, instance in aws_db_instance.rds_postgres :
    key => instance.db_name
  }
}

# Output database usernames
output "db_usernames" {
  description = "Database usernames"
  value = {
    for key, instance in aws_db_instance.rds_postgres :
    key => instance.username
  }
}