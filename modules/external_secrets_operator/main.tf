################################################################################
# External Secrets Operator Module
################################################################################

# Create namespace for ESO
resource "kubernetes_namespace" "eso" {
  metadata {
    name = "external-secrets"
    labels = {
      name        = "external-secrets"
      environment = var.environment
      project     = var.project_name
    }
  }
}

# Install External Secrets Operator using Helm
resource "helm_release" "external_secrets" {
  name       = "external-secrets"
  repository = "https://charts.external-secrets.io"
  chart      = "external-secrets"
  namespace  = kubernetes_namespace.eso.metadata[0].name
  version    = var.eso_chart_version

  values = [
    yamlencode({
      installCRDs = true
      serviceAccount = {
        create = false
        name   = kubernetes_service_account.external_secrets_operator.metadata[0].name
      }
    })
  ]

  depends_on = [
    kubernetes_service_account.external_secrets_operator
  ]
}

# IAM assume role policy for ESO
data "aws_iam_policy_document" "eso_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"
    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${replace(var.cluster_oidc_issuer_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:${kubernetes_namespace.eso.metadata[0].name}:external-secrets"]
    }
  }
}

# IAM role for ESO
resource "aws_iam_role" "eso" {
  name               = "${var.project_name}-${var.environment}-eks-external-secrets-operator"
  assume_role_policy = data.aws_iam_policy_document.eso_assume_role.json

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.environment}-eks-external-secrets-operator"
    }
  )
}

# Attach SecretsManagerReadWrite policy to ESO role
resource "aws_iam_role_policy_attachment" "eso_secrets_manager" {
  role       = aws_iam_role.eso.name
  policy_arn = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
}

# Kubernetes service account for ESO
resource "kubernetes_service_account" "external_secrets_operator" {
  metadata {
    name      = "external-secrets"
    namespace = kubernetes_namespace.eso.metadata[0].name
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.eso.arn
    }
    labels = {
      environment = var.environment
      project     = var.project_name
    }
  }
}

# ClusterSecretStore for AWS Secrets Manager (accessible from all namespaces)
resource "kubernetes_manifest" "cluster_secret_store" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1alpha1"
    "kind"       = "ClusterSecretStore"
    "metadata" = {
      "name" = "${var.project_name}-${var.environment}-secret-store"
    }
    "spec" = {
      "provider" = {
        "aws" = {
          "service" = "SecretsManager"
          "region"  = var.aws_region
          "auth" = {
            "jwt" = {
              "serviceAccountRef" = {
                "name"      = kubernetes_service_account.external_secrets_operator.metadata[0].name
                "namespace" = kubernetes_namespace.eso.metadata[0].name
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.external_secrets
  ]
}