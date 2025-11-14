variable "description" {
  type        = string
  description = "The description for the Amplify app"
  default     = null
}

variable "environment" {
  type        = string
  description = "The environment for the Amplify app"
  default     = null
}

variable "repository" {
  type        = string
  description = "The repository for the Amplify app"
  default     = null
}

variable "platform" {
  type        = string
  description = "The platform or framework for the Amplify app"
  default     = "WEB"
}

variable "access_token" {
  type        = string
  description = <<-EOT
    The personal access token for a third-party source control system for the Amplify app.
    The personal access token is used to create a webhook and a read-only deploy key. The token is not stored.
    Make sure that the account where the token is created has access to the repository.
    EOT
  default     = null
  sensitive   = true
}

variable "oauth_token" {
  type        = string
  description = <<-EOT
    The OAuth token for a third-party source control system for the Amplify app.
    The OAuth token is used to create a webhook and a read-only deploy key.
    The OAuth token is not stored.
    EOT
  default     = null
  sensitive   = true
}

variable "auto_branch_creation_config" {
  type = object({
    basic_auth_credentials        = optional(string)
    build_spec                    = optional(string)
    enable_auto_build             = optional(bool)
    enable_basic_auth             = optional(bool)
    enable_performance_mode       = optional(bool)
    enable_pull_request_preview   = optional(bool)
    framework                     = optional(string)
    pull_request_environment_name = optional(string)
    stage                         = optional(string)
    environment_variables         = optional(map(string))
  })
  description = "The automated branch creation configuration for the Amplify app"
  default     = null
}

variable "auto_branch_creation_patterns" {
  type        = list(string)
  description = "The automated branch creation glob patterns for the Amplify app"
  default     = []
}

variable "basic_auth_credentials" {
  type        = string
  description = "The credentials for basic authorization for the Amplify app"
  default     = null
}

variable "build_spec" {
  type        = string
  description = <<-EOT
    The [build specification](https://docs.aws.amazon.com/amplify/latest/userguide/build-settings.html) (build spec) for the Amplify app.
    If not provided then it will use the `amplify.yml` at the root of your project / branch.
    EOT
  default     = null
}

variable "enable_auto_branch_creation" {
  type        = bool
  description = "Enables automated branch creation for the Amplify app"
  default     = false
}

variable "enable_basic_auth" {
  type        = bool
  description = <<-EOT
    Enables basic authorization for the Amplify app.
    This will apply to all branches that are part of this app.
    EOT
  default     = false
}

variable "enable_branch_auto_build" {
  type        = bool
  description = "Enables auto-building of branches for the Amplify App"
  default     = true
}

variable "enable_branch_auto_deletion" {
  type        = bool
  description = "Automatically disconnects a branch in the Amplify Console when you delete a branch from your Git repository"
  default     = true
}

variable "environment_variables" {
  type        = map(string)
  description = "The environment variables for the Amplify app"
  default     = {
    "_CUSTOM_IMAGE" = "amplify:al2023"
    "NODE_OPTIONS" = "--max-old-space-size=16384"
    # "_LIVE_UPDATES" = "[{\"pkg\":\"node\",\"type\":\"nvm\",\"version\":\"20.0.0\"}]"
    "_LIVE_UPDATES" = "[{\"pkg\":\"node\",\"type\":\"nvm\",\"version\":\"20.19.0\"}]"
  }
}

variable "iam_service_role_arn" {
  type        = list(string)
  description = <<-EOT
    The AWS Identity and Access Management (IAM) service role for the Amplify app.
    If not provided, a new role will be created if the variable `iam_service_role_enabled` is set to `true`.
    EOT
  default     = []
  nullable    = false
}

variable "iam_service_role_enabled" {
  type        = bool
  description = "Flag to create the IAM service role for the Amplify app"
  default     = false
  nullable    = false
}

variable "iam_service_role_actions" {
  type        = list(string)
  description = <<-EOT
    List of IAM policy actions for the AWS Identity and Access Management (IAM) service role for the Amplify app.
    If not provided, the default set of actions will be used for the role if the variable `iam_service_role_enabled` is set to `true`.
    EOT
  default     = []
  nullable    = false
}

variable "custom_headers" {
  type        = string
  description = "The custom headers for the Amplify app, allows specifying headers for every HTTP response. Must adhere to AWS's format: https://docs.aws.amazon.com/amplify/latest/userguide/custom-headers.html"
  default     = null
}

variable "custom_rules" {
  type = list(object({
    condition = optional(string)
    source    = string
    status    = optional(string)
    target    = string
  }))
  description = "The custom rules to apply to the Amplify App"
  default = [
    {
      source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf|map|json)$)([^.]+$)/>"
      status = "200"
      target = "/index.html"
    },
    {
      source = "/<*>"
      status = "404"
      target = "/index.html"
    }
  ]
  nullable    = false
}

variable "app_name" {
  description = "The name of the Amplify app"
  type        = string
}

variable "bitbucket_oauth_client_id" {
  description = "Bitbucket OAuth consumer client ID"
  type        = string
  sensitive = true
}

variable "bitbucket_workspace" {
  description = "Bitbucket workspace"
  type        = string
}

variable "bitbucket_oauth_secret" {
  description = "Bitbucket OAuth consumer secret"
  type        = string
  sensitive = true
}

variable "framework" {
    description = "The name of the framework to be deployed"
  type        = string
  default = "React"
}

variable "app_id" {
  description = "The name of the Amplify app"
  type        = string
  default     = ""
}

variable "environments" {
  type = map(object({
    branch_name           = optional(string)
    enable_auto_build     = optional(bool)
    stage                 = optional(string)
    framework             = optional(string)
    enable_notification   = optional(bool)
    enable_performance_mode = optional(bool)
    environment_variables = optional(map(string))
    webhook_enabled               = optional(bool, false)
  }))
  description = "The configuration of the environments for the Amplify App"
  default     = {}
  nullable    = false
}

variable "tags" {
  description = "Additional tags (e.g. map('BusinessUnit','XYZ')"
  type        = map(string)
  default     = {}
}

variable "domains" {
  type = map(object({
    domain_name = string
    enable_auto_sub_domain = optional(bool, false)
    wait_for_verification  = optional(bool, false)
    sub_domain = list(object({
      branch_name = string
      prefix      = optional(string)
    }))
  }))
  description = "Amplify custom domain configurations"
  default     = {}
}
