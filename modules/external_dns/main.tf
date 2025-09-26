################################################################################
# External DNS Module
################################################################################

resource "helm_release" "external_dns" {
  name             = var.helm_chart_name
  repository       = var.helm_chart_repo
  chart            = var.helm_chart_release_name
  namespace        = var.namespace
  create_namespace = var.create_namespace
  version = var.versions

  values = [templatefile("${path.module}/values.yaml", {
    cloudflare_api_token = var.cloudflare_api_token
    cluster_name         = var.cluster_name
    domain_filters       = join(",", var.domain_filters)  
  })]
}