resource "aws_codepipeline" "pipeline" {
  for_each = var.applications
  
  name     = "${var.environment}-${var.project_name}-${each.key}-${var.source_repo_branch}-pipeline"
  role_arn = aws_iam_role.codepipeline.arn
  pipeline_type  = "V2"
  
  artifact_store {
    location = var.s3_bucket_name
    type     = "S3"
  }

  stage {
    name = "Source"

    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["source_output"]

      configuration = {
        ConnectionArn    = data.aws_codestarconnections_connection.bitbucket_connection.id
        FullRepositoryId = each.value.repository_id
        BranchName       = var.source_repo_branch
      }
    }
  }

  stage {
    name = "Build"

    action {
      name             = "Build"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source_output"]
      output_artifacts = ["build_output"]
      version          = "1"

      configuration = {
        ProjectName = "${var.environment}-${var.project_name}-${each.key}-build-${var.source_repo_branch}"
      }
    }
  }

  # stage {
  #   name = "Manual_Approval"
  #   action {
  #     name     = "Manual-Approval"
  #     category = "Approval"
  #     owner    = "AWS"
  #     provider = "Manual"
  #     version  = "1"
  #   }
  # }
}
