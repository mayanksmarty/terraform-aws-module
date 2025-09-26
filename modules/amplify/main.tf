
locals {
  enabled = var.app_id == "" ? true : false
  environments = { for k, v in var.environments : k => v if local.enabled }
  domains = { for k, v in var.domains : k => v if local.enabled }
  # branch_env_files = { for k, v in local.environments : 
  #   k => "${path.root}/.env.${lookup(v, "branch_name", k)}" 
  # } #not needed now as im using secret manger not .env.dev, or .env.qa in my root folder
  
  #Create a map of branch names to environment variables
  # branch_env_vars = { for branch, file_path in local.branch_env_files : 
  #   branch => fileexists(file_path) ? {
  #     for tuple in regexall("(.*?)=(.*)", file(file_path)) : tuple[0] => tuple[1]
  #   } : {}
  # } #not needed now to convert file to tuple as im using secret manger not .env.dev, or .env.qa in my root folder
  # secret_names = { for k, v in local.environments :
  #   k => "${k}/${var.app_name}"
  # }
  
  # Backend-specific variables that should be excluded from Amplify environment
  backend_excluded_vars = toset([
    "TF_STATE_BUCKET",
    "TF_STATE_KEY",
    "TF_BACKEND_REGION",
    "AWS_ACCESS_KEY_ID",
    "AWS_SECRET_ACCESS_KEY",
    "AWS_REGION",
    "BITBUCKET_OAUTH_CLIENT_ID",
    "BITBUCKET_OAUTH_SECRET",
    "CLOUDFLARE_API_TOKEN",
    "CLOUDFLARE_ZONE_ID"
  ])
}
# data "aws_secretsmanager_secret" "environment" {
#   for_each = local.environments
#   name     = local.secret_names[each.key]
# }

# data "aws_secretsmanager_secret_version" "environment_vars" {
#   for_each = local.environments
#   secret_id = data.aws_secretsmanager_secret.environment[each.key].id
# }

data "http" "bitbucket_oauth_token" {
  url    = "https://${var.bitbucket_oauth_client_id}:${var.bitbucket_oauth_secret}@bitbucket.org/site/oauth2/access_token"
  method = "POST"

  request_headers = {
    Content-Type : "application/x-www-form-urlencoded"
    Accept = "application/json"
  }

  request_body = "grant_type=client_credentials"
}

resource "aws_amplify_app" "default" {
  count = local.enabled ? 1 : 0

  name        = var.app_name
  description = var.description
  repository  = var.repository
  platform    = var.platform

  #access_token                  = var.access_token
  oauth_token                   =  jsondecode(data.http.bitbucket_oauth_token.response_body).access_token
  auto_branch_creation_patterns = var.auto_branch_creation_patterns
  basic_auth_credentials        = var.basic_auth_credentials
  build_spec                    = templatefile("${path.module}/${var.framework}.tpl", { framework = var.framework })
  enable_auto_branch_creation   = var.enable_auto_branch_creation
  enable_branch_auto_deletion   = var.enable_branch_auto_deletion
  enable_basic_auth             = var.enable_basic_auth
  enable_branch_auto_build      = var.enable_branch_auto_build
  environment_variables         = var.environment_variables != null ? {
    for k, v in var.environment_variables : k => v
    if k != null && k != "" && v != null && v != ""
  } : {}
  custom_headers                = var.custom_headers

  #iam_service_role_arn = local.iam_service_role_arn

  dynamic "custom_rule" {
    for_each = var.custom_rules

    content {
      condition = lookup(custom_rule.value, "condition", null)
      source    = custom_rule.value.source
      status    = lookup(custom_rule.value, "status", null)
      target    = custom_rule.value.target
    }
  }

  dynamic "auto_branch_creation_config" {
    for_each = var.auto_branch_creation_config != null ? [true] : []

    content {
      basic_auth_credentials        = lookup(var.auto_branch_creation_config, "basic_auth_credentials", null)
      build_spec                    = lookup(var.auto_branch_creation_config, "build_spec", null)
      enable_auto_build             = lookup(var.auto_branch_creation_config, "enable_auto_build", null)
      enable_basic_auth             = lookup(var.auto_branch_creation_config, "enable_basic_auth", null)
      enable_performance_mode       = lookup(var.auto_branch_creation_config, "enable_performance_mode", null)
      enable_pull_request_preview   = lookup(var.auto_branch_creation_config, "enable_pull_request_preview", null)
      environment_variables         = lookup(var.auto_branch_creation_config, "environment_variables", null)
      framework                     = lookup(var.auto_branch_creation_config, "framework", null)
      pull_request_environment_name = lookup(var.auto_branch_creation_config, "pull_request_environment_name", null)
      stage                         = lookup(var.auto_branch_creation_config, "stage", null)
    }
  }

  tags = var.tags
}

resource "aws_amplify_branch" "default" {
  for_each = local.environments

  app_id = one(aws_amplify_app.default[*].id)

  branch_name             = lookup(each.value, "branch_name", each.key)
  enable_auto_build       = lookup(each.value, "enable_auto_build", null)
  enable_notification     = lookup(each.value, "enable_notification", null)
  enable_performance_mode = lookup(each.value, "enable_performance_mode", null)
  framework               = lookup(each.value, "framework", null)
  stage                   = lookup(each.value, "stage", null)
  environment_variables   = lookup(each.value, "environment_variables", null) != null ? {
    for k, v in lookup(each.value, "environment_variables", {}) : k => v
    if k != null && k != "" && v != null && v != ""
  } : null
  
  # Use environment variables from .env file
  # environment_variables   = lookup(local.branch_env_vars, each.key, {})
  # environment_variables = try(
  #   {
  #     for k, v in jsondecode(data.aws_secretsmanager_secret_version.environment_vars[each.key].secret_string) :
  #     k => v if !contains(local.backend_excluded_vars, k)
  #   },
  #   {}
  # )

  tags = var.tags
}

resource "aws_amplify_domain_association" "default" {
  for_each = local.domains

  app_id                 = one(aws_amplify_app.default[*].id)
  domain_name            = each.value.domain_name
  enable_auto_sub_domain = lookup(each.value, "enable_auto_sub_domain", null)
  wait_for_verification  = lookup(each.value, "wait_for_verification", null)

  dynamic "sub_domain" {
    for_each = lookup(each.value, "sub_domain")

    content {
      branch_name = aws_amplify_branch.default[each.key].branch_name
      prefix      = sub_domain.value.prefix
    }
  }
}


resource "aws_amplify_webhook" "default" {
  for_each = { for k, v in local.environments : k => v if lookup(v, "webhook_enabled", false) }

  app_id      = one(aws_amplify_app.default[*].id)
  branch_name = aws_amplify_branch.default[each.key].branch_name
  description = format("trigger-%s", aws_amplify_branch.default[each.key].branch_name)

  # NOTE: We trigger the webhook via local-exec so as to kick off the first build on creation of Amplify App
  provisioner "local-exec" {
    command = "curl -X POST -d {} '${self.url}&operation=startbuild' -H 'Content-Type:application/json'"
  }
  depends_on = [aws_amplify_branch.default]
}

resource "null_resource" "amplify_webhook_trigger" {
  for_each = {
    for k, v in local.environments : k => v if lookup(v, "webhook_enabled", false)
  }
  
  triggers = {
    always_run = timestamp()
    environment = each.key
  }
  
  
  provisioner "local-exec" {
    command = <<-EOT
      FLAG_FILE=".terraform/amplify_${each.key}_created"
      if [ ! -f "$FLAG_FILE" ]; then
        echo "First run detected, skipping webhook trigger"
        touch "$FLAG_FILE"
      else
        echo "Subsequent run detected, triggering webhook"
        curl -X POST -d {} '${aws_amplify_webhook.default[each.key].url}&operation=startbuild' -H 'Content-Type:application/json'
      fi
    EOT
  }
  
  depends_on = [aws_amplify_webhook.default]
}
output "domain_associations" {
  description = "Created domain associations"
  value       = aws_amplify_domain_association.default
}

output "certificate_verification_dns_records" {
  description = "DNS records needed for certificate verification"
  value = {
    for k, v in aws_amplify_domain_association.default : k => {
      name = split(" ", v.certificate_verification_dns_record)[0]
      type = "CNAME"
      value = split(" ", v.certificate_verification_dns_record)[2]
    }
  }
}

output "domain_routing_records" {
  description = "DNS records needed for domain routing"
  value = flatten([
    for domain_key, domain in aws_amplify_domain_association.default : [
      for subdomain in domain.sub_domain : {
        domain = domain.domain_name
        name = element(split(".", domain.domain_name), 0) 
        type = "CNAME"
        value = trim(split("CNAME", subdomain.dns_record)[1]," ")
        branch = subdomain.branch_name
      }
    ]
  ])
}

output "amplify_app_id" {
  description = "The ID of the Amplify app"
  value       = local.enabled ? aws_amplify_app.default[0].id : null
}

output "amplify_app_arn" {
  description = "The ARN of the Amplify app"
  value       = local.enabled ? aws_amplify_app.default[0].arn : null
}
