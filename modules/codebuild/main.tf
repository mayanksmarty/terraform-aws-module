resource "aws_codebuild_project" "CodeBuild_Project" {
    for_each = var.applications
    
    name = "${var.environment}-${var.project_name}-${each.key}-build-${var.source_repo_branch}"
    service_role = aws_iam_role.codebuildrole[each.key].arn

    artifacts {
        name                   = "${var.project_name}-${each.key}-build"
        override_artifact_name = false
        packaging              = "NONE"
        type                   = "CODEPIPELINE"
    }

    cache {
        type  = "NO_CACHE"
    }
    
    environment {
        compute_type                = "BUILD_GENERAL1_MEDIUM"
        image                       = "aws/codebuild/amazonlinux2-x86_64-standard:4.0"
        image_pull_credentials_type = "CODEBUILD"
        type                        = "LINUX_CONTAINER"
        
        environment_variable {
            name  = "REPOSITORY_URI"
            value = each.value.repository_uri
        }
        environment_variable {
            name  = "APPLICATION"
            value = each.key
        }
        environment_variable {
            name  = "DEPLOYMENT_NAME"
            value = each.value.deployment_name
        }
        environment_variable {
            name  = "NAMESPACE"
            value = each.value.namespace
        }
    }

    source {
        git_clone_depth = 0
        type           = "CODEPIPELINE"
        buildspec      = templatefile("${path.module}/templates/buildspec.yml", {
            repository_uri   = each.value.repository_uri
            environment      = var.source_repo_branch
            project_name     = var.project_name
            application_name = each.key
            cluster_name     = var.cluster_name
            deployment_name  = each.value.deployment_name
            namespace        = each.value.namespace
        })
    }
}

resource "aws_iam_role" "codebuildrole" {
    for_each = var.applications
    
    name = "${var.environment}-codebuild-servie-role-${var.project_name}-${each.key}-${var.source_repo_branch}"
    assume_role_policy    = jsonencode(
        {
            Statement = [
                {
                    Action    = "sts:AssumeRole"
                    Effect    = "Allow"
                    Principal = {
                        Service = "codebuild.amazonaws.com"
                    }
                },
            ]
            Version   = "2012-10-17"
        }
    )
    description           = "Allows CodeBuild to call AWS services on your behalf."
    force_detach_policies = false
    max_session_duration  = 3600
   

}

# Separate IAM role policy resource (replaces deprecated inline_policy)
resource "aws_iam_role_policy" "codebuild_policy" {
    for_each = var.applications
    
    name = "${var.source_repo_branch}-servierole-${var.project_name}-${each.key}"
    role = aws_iam_role.codebuildrole[each.key].id
    
    policy = jsonencode({
        Statement = [
            {
                Action   = [
                    "logs:CreateLogGroup",
                    "logs:CreateLogStream",
                    "logs:PutLogEvents",
                ]
                Effect   = "Allow"
                Resource = [
                    "*",
                ]
            },
            {
                Action   = [
                    "s3:PutObject",
                    "s3:GetObject",
                    "s3:GetObjectVersion",
                    "s3:GetBucketAcl",
                    "s3:GetBucketLocation",
                ]
                Effect   = "Allow"
                Resource = [
                    "arn:aws:s3:::${var.s3_bucket_name}",
                    "arn:aws:s3:::${var.s3_bucket_name}/*",
                ]
            },
            {
                Action   = [
                    "lambda:GetAlias",
                    "lambda:ListVersionsByFunction",
                ]
                Effect   = "Allow"
                Resource = [
                    "*",
                ]
            },
            {
                Action   = [
                    "cloudformation:GetTemplate",
                ]
                Effect   = "Allow"
                Resource = [
                    "*",
                ]
            },
            {
                Action   = [
                    "codebuild:CreateReportGroup",
                    "codebuild:CreateReport",
                    "codebuild:UpdateReport",
                    "codebuild:BatchPutTestCases",
                    "codebuild:BatchPutCodeCoverages",
                ]
                Effect   = "Allow"
                Resource = [
                    "*",
                ]
            },
            {
                Action   = [
                    "eks:DescribeCluster",
                    "eks:ListClusters",
                    "eks:UpdateKubeconfig",
                ]
                Effect   = "Allow"
                Resource = [
                    "*",
                ]
            },
            {
                Action   = [
                    "secretsmanager:GetSecretValue",
                ]
                Effect   = "Allow"
                Resource = [
                    "arn:aws:secretsmanager:*:*:secret:devops*",
                ]
            },
        ]
        Version   = "2012-10-17"
    })
}
# Managed policy attachments (replaces deprecated managed_policy_arns)
resource "aws_iam_role_policy_attachment" "codebuild_ecr_policy" {
    for_each = var.applications
    
    role       = aws_iam_role.codebuildrole[each.key].name
    policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser"
}

resource "aws_iam_role_policy_attachment" "codebuild_s3_policy" {
    for_each = var.applications
    
    role       = aws_iam_role.codebuildrole[each.key].name
    policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}


data "aws_caller_identity" "default" {}
