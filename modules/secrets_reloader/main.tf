################################################################################
# Secrets Reloader Module
################################################################################

resource "helm_release" "secrets_reloader" {
  name             = var.helm_chart_name
  repository       = var.helm_chart_repo
  chart            = var.helm_chart_release_name
  namespace        = var.namespace
  create_namespace = var.create_namespace
  version          = var.chart_version

  values = [templatefile("${path.module}/values.yaml", null)]
}