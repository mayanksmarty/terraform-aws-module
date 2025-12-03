variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

variable "services" {
  description = "Map of services and their configurations"
  type = map(object({
    database_config = optional(object({
      username = string
      password = string
      db_name  = string
      port     = number
      endpoint = string
    }))
    redis_config = optional(object({
      redis_url = string
    }))
    kafka_config = optional(object({
      broker_url = string
    }))
    bucket_config = optional(object({
      bucket_name = string
    }))
    additional_env_vars = optional(map(string))
  }))
  default = {}
}