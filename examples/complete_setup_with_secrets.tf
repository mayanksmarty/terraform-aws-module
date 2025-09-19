# Example: Complete setup with RDS, ElastiCache, Kafka, and Secrets Manager
# This shows how to use the secrets_manager module after all infrastructure is created

locals {
  cluster_name = "${var.environment}-${var.project_name}-eks"
  
  # Define your services that need secrets
  services = {
    "game-service" = {
      database_config = {
        username = module.rds_postgres.db_usernames["game_db"]
        password = module.rds_postgres.database_configs["game_db"].password
        db_name  = module.rds_postgres.db_names["game_db"]
        port     = module.rds_postgres.db_ports["game_db"]
        endpoint = module.rds_postgres.db_endpoints["game_db"]
      }
      redis_config = module.elastic_cache.redis_config
      kafka_config = module.kafka.kafka_config
      additional_env_vars = {
        SERVICE_NAME = "game-service"
        LOG_LEVEL    = "info"
      }
    }
    
    "user-service" = {
      database_config = {
        username = module.rds_postgres.db_usernames["user_db"]
        password = module.rds_postgres.database_configs["user_db"].password
        db_name  = module.rds_postgres.db_names["user_db"]
        port     = module.rds_postgres.db_ports["user_db"]
        endpoint = module.rds_postgres.db_endpoints["user_db"]
      }
      redis_config = module.elastic_cache.redis_config
      kafka_config = module.kafka.kafka_config
      additional_env_vars = {
        SERVICE_NAME = "user-service"
        LOG_LEVEL    = "debug"
      }
    }
  }
}

# VPC Module (assumed to exist)
module "vpc" {
  source = "../modules/vpc"
  
  environment  = var.environment
  project_name = var.project_name
  # ... other vpc variables
}

# RDS Postgres Module
module "rds_postgres" {
  source = "../modules/rds_postgres"
  
  environment  = var.environment
  project_name = var.project_name
  name         = "${var.environment}-${var.project_name}"
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.database_subnet_ids
  
  rds_instances = {
    game_db = {
      identifier        = "game-db"
      allocated_storage = 20
      instance_class    = "db.t3.micro"
      engine            = "postgres"
      engine_version    = "16.1"
      username          = "postgres"
    }
    user_db = {
      identifier        = "user-db"
      allocated_storage = 20
      instance_class    = "db.t3.micro"
      engine            = "postgres"
      engine_version    = "16.1"
      username          = "postgres"
    }
  }
  
  tags = var.tags
}

# ElastiCache Redis Module
module "elastic_cache" {
  source = "../modules/elastic_cache"
  
  create                 = true
  create_replication_group = true
  
  environment  = var.environment
  project_name = var.project_name
  name         = "${var.environment}-${var.project_name}"
  
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.elasticache_subnet_ids
  
  engine         = "valkey"
  node_type      = "cache.t3.micro"
  num_cache_clusters = 1
  
  # Optional: Set auth token for Redis
  auth_token = "your-redis-auth-token-here"
  transit_encryption_enabled = true
  at_rest_encryption_enabled = true
  
  tags = var.tags
}

# Kafka MSK Module
module "kafka" {
  source = "../modules/kafka"
  
  enabled      = true
  environment  = var.environment
  name         = "${var.environment}-${var.project_name}"
  
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.kafka_subnet_ids
  
  kafka_version          = "2.8.1"
  broker_instance_type   = "kafka.t3.small"
  broker_per_zone        = 1
  broker_volume_size     = 20
  
  # Security settings
  client_broker = "TLS"
  encryption_in_cluster = true
  
  tags = var.tags
}

# EKS Module (assumed to exist)
module "eks" {
  source = "../modules/eks"
  
  environment  = var.environment
  project_name = var.project_name
  cluster_name = local.cluster_name
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.private_subnet_ids
  
  # ... other eks variables
  tags = var.tags
}

# Secrets Manager Module - MUST come after all infrastructure
module "secrets_manager" {
  source = "../modules/secrets_manager"
  
  environment = var.environment
  services    = local.services
  
  tags = merge(var.tags, {
    Module = "secrets-manager"
  })
  
  # Ensure this runs after all infrastructure is created
  depends_on = [
    module.rds_postgres,
    module.elastic_cache,
    module.kafka
  ]
}

# CodeBuild Module
module "codebuild" {
  source = "../modules/codebuild"
  
  applications       = var.applications
  project_name      = var.project_name
  environment       = var.environment
  cluster_name      = local.cluster_name
  source_repo_branch = var.source_repo_branch
  s3_bucket_name    = var.s3_bucket_name
  
  # Ensure secrets are created before CodeBuild
  depends_on = [module.secrets_manager]
}

# CodePipeline Module
module "codepipeline" {
  source = "../modules/codepipeline"
  
  applications       = var.applications
  project_name      = var.project_name
  environment       = var.environment
  source_repo_branch = var.source_repo_branch
  s3_bucket_name    = var.s3_bucket_name
  
  depends_on = [module.codebuild]
}