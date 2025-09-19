output "secret_arns" {
  description = "ARNs of the created secrets"
  value = {
    for service_name, secret in aws_secretsmanager_secret.service_credentials :
    service_name => secret.arn
  }
}

output "secret_names" {
  description = "Names of the created secrets"
  value = {
    for service_name, secret in aws_secretsmanager_secret.service_credentials :
    service_name => secret.name
  }
}

output "secret_ids" {
  description = "IDs of the created secrets"
  value = {
    for service_name, secret in aws_secretsmanager_secret.service_credentials :
    service_name => secret.id
  }
}