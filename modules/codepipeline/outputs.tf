output "pipeline_names" {
  description = "Names of the CodePipeline pipelines"
  value       = { for k, v in aws_codepipeline.pipeline : k => v.name }
}

output "pipeline_arns" {
  description = "ARNs of the CodePipeline pipelines"
  value       = { for k, v in aws_codepipeline.pipeline : k => v.arn }
}

output "codepipeline_role_arn" {
  description = "ARN of the CodePipeline IAM role"
  value       = aws_iam_role.codepipeline.arn
}