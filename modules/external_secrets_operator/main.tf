################################################################################
# External Secrets Operator Module
################################################################################

resource "null_resource" "configure_kubectl" {
  triggers = {
    cluster_endpoint = var.cluster_name  # or however you reference your EKS cluster
  }

  provisioner "local-exec" {
    command = <<-EOF
      #!/bin/bash
      set -e
      
      echo "Configuring kubectl for EKS cluster..."
      CLUSTER_NAME="${var.cluster_name}"
      
      echo "Cluster name: $CLUSTER_NAME"
      
      # Update kubeconfig
      aws eks update-kubeconfig --name "$CLUSTER_NAME" --region "${var.aws_region}" --profile deployment
      
      # Verify connection
      kubectl cluster-info
      kubectl get nodes
      
      echo "kubectl configured successfully"
    EOF
    
    interpreter = ["/bin/bash", "-c"]
  }

  depends_on = [
    # Add your EKS cluster resource here
    # For example: module.eks.cluster_id or aws_eks_cluster.main
  ]
}

# Create namespace for ESO
resource "kubernetes_namespace" "eso" {
  metadata {
    name = "external-secrets"
    labels = {
      name    = "external-secrets"
      project = var.project_name
    }
  }
  
  depends_on = [
    null_resource.configure_kubectl  # Ensure kubectl is configured first
  ]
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
  
  depends_on = [
    null_resource.configure_kubectl
  ]
}

# Install External Secrets Operator using Helm
resource "helm_release" "external_secrets" {
  name             = "external-secrets"
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"
  namespace        = kubernetes_namespace.eso.metadata[0].name
  version          = var.eso_chart_version
  create_namespace = false  # Already created above
  
  cleanup_on_fail = true
  force_update    = true
  timeout         = 600

  values = [
    yamlencode({
      installCRDs = true
      serviceAccount = {
        create = false
        name   = kubernetes_service_account.external_secrets_operator.metadata[0].name
      }
      webhook = {
        failurePolicy  = "Ignore"
        timeoutSeconds = 10
      }
    })
  ]

  depends_on = [
    kubernetes_service_account.external_secrets_operator,
    kubernetes_namespace.eso,
    null_resource.configure_kubectl
  ]
}

# Cleanup resources before destroying
resource "null_resource" "cleanup_eso_resources" {
  triggers = {
    helm_release_id = helm_release.external_secrets.id
  }

  provisioner "local-exec" {
    when    = destroy
    command = <<-EOF
      #!/bin/bash
      set +e  # Don't fail on errors
      
      echo "Cleaning up External Secrets resources..."
      
      # Check if kubectl is available and configured
      if command -v kubectl &> /dev/null && kubectl cluster-info &> /dev/null; then
        echo "kubectl is available, proceeding with cleanup..."
        
        kubectl delete externalsecrets --all --all-namespaces --ignore-not-found=true --timeout=60s || true
        kubectl delete secretstores --all --all-namespaces --ignore-not-found=true --timeout=60s || true
        kubectl delete clustersecretstores --all --ignore-not-found=true --timeout=60s || true
        
        echo "Cleanup completed"
      else
        echo "kubectl not available or not configured, skipping cleanup"
      fi
      
      exit 0  # Always exit successfully
    EOF
    
    interpreter = ["/bin/bash", "-c"]
    on_failure  = continue
  }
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
      values   = ["system:serviceaccount:${var.namespace}:external-secrets"]
    }
  }
}

# IAM role for ESO
resource "aws_iam_role" "eso" {
  name               = "${var.project_name}-eks-external-secrets-operator"
  assume_role_policy = data.aws_iam_policy_document.eso_assume_role.json

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-eks-external-secrets-operator"
    }
  )
}

# Attach SecretsManagerReadWrite policy to ESO role
resource "aws_iam_role_policy_attachment" "eso_secrets_manager" {
  role       = aws_iam_role.eso.name
  policy_arn = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
}


# ClusterSecretStore for AWS Secrets Manager (accessible from all namespaces)
resource "kubectl_manifest" "cluster_secret_store" {
  yaml_body = yamlencode({
    apiVersion = "external-secrets.io/v1"
    kind       = "ClusterSecretStore"
    metadata = {
      name = "${var.project_name}-secret-store"
    }
    spec = {
      provider = {
        aws = {
          service = "SecretsManager"
          region  = var.aws_region
          auth = {
            jwt = {
              serviceAccountRef = {
                name      = kubernetes_service_account.external_secrets_operator.metadata[0].name
                namespace = var.namespace
              }
            }
          }
        }
      }
    }
  })

  depends_on = [
    helm_release.external_secrets
  ]
}

