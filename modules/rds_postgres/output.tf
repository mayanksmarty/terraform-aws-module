# Output database passwords with their identifiers for AWS Secrets Manager
output "db_passwords" {
  description = "Database passwords with their identifiers for AWS Secrets Manager"
  value = {
    for key, instance in aws_db_instance.rds_postgres :
    instance.identifier => random_password.db_password[key].result
  }
  sensitive = true
}