output "project_names" {
  description = "Names of the CodeBuild projects"
  value       = { for k, v in aws_codebuild_project.CodeBuild_Project : k => v.name }
}

output "project_arns" {
  description = "ARNs of the CodeBuild projects"
  value       = { for k, v in aws_codebuild_project.CodeBuild_Project : k => v.arn }
}

output "codebuild_role_arns" {
  description = "ARNs of the CodeBuild IAM roles"
  value       = { for k, v in aws_iam_role.codebuildrole : k => v.arn }
}