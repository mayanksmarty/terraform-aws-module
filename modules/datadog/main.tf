

resource "helm_release" "datadog_agent" {
  name       = var.helm_chart_name
  repository = var.helm_chart_repo
  chart      = var.helm_chart_release_name
  namespace        = var.namespace
  create_namespace = var.create_namespace
  version    =  var.versions
  set = [
    {
      name  = "clusterAgent.enabled"
      value = var.enable_dd_cluster_agent
    },
    {
      name  = "clusterAgent.metricsProvider.enabled"
      value = var.enable_metrics_provider
    },
    {
      name  = "datadog.site"
      value = var.datadog_agent_site
    }
  ]

  set_sensitive = [
    {
      name  = "datadog.apiKey"
      value = var.datadog_api_key
    },
    {
      name  = "datadog.appKey"
      value = var.datadog_app_key
    }
  ]

  values = [templatefile("${path.module}/values.yaml",{})]

}

