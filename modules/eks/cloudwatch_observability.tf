# IAM policy document for CloudWatch Observability IRSA
data "aws_iam_policy_document" "cloudwatch_observability_irsa" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.oidc_provider[0].arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${try(replace(aws_eks_cluster.this[0].identity[0].oidc[0].issuer, "https://", ""),null)}:sub"

      values = [
        "system:serviceaccount:amazon-cloudwatch:cloudwatch-agent"
      ]
    }

    effect = "Allow"
  }
}

# IAM role for CloudWatch Observability
resource "aws_iam_role" "cloudwatch_observability" {
  name               = "AmazonCloudWatchObservabilityRole-${var.cluster_name}"
  assume_role_policy = data.aws_iam_policy_document.cloudwatch_observability_irsa.json
}

# Attach the AWS managed CloudWatch Agent Server Policy
resource "aws_iam_role_policy_attachment" "cloudwatch_observability_policy" {
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  role       = aws_iam_role.cloudwatch_observability.name
}