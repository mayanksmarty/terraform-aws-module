resource "helm_release" "metrics_server" {
  name             = var.helm_chart_name
  repository       = var.metrics_server_helm_repo
  chart            = "metrics-server"
  create_namespace = true
  namespace        = var.metrics_server_namespace

  #   set = [
  #   {
  #   for_each = var.metrics_server_settings
  #   content = {
  #     name  = set.key
  #     value = set.value
  #   }
  # }
  # ]

   set = [for k, v in  var.metrics_server_settings : {
    name = k
    value = v
  }]

}
