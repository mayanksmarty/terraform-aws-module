data "aws_iam_policy_document" "fluent-bit_irsa" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.cluster_identity_oidc_issuer_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${try(replace(var.cluster_identity_oidc_issuer, "https://", ""),null)}:sub"

      values = [
        "system:serviceaccount:amazon-cloudwatch:fluent-bit"
      ]
    }

    effect = "Allow"
  }
}

# IAM role for CloudWatch Observability
resource "aws_iam_role" "fluent-bit" {
  name               = "fluent-bit-${var.cluster_name}"
  assume_role_policy = data.aws_iam_policy_document.fluent-bit_irsa.json
}

# Attach the AWS managed CloudWatch Agent Server Policy
resource "aws_iam_role_policy_attachment" "fluent-bit_policy" {
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  role       = aws_iam_role.fluent-bit.name
}