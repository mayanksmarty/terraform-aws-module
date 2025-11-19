resource "helm_release" "fluent-bit" {
  name       = var.helm_chart_name
  repository = "https://fluent.github.io/helm-charts"
  chart      = "fluent-bit"
  upgrade_install = true
  create_namespace = true
  namespace  = var.namespace
  

  values = [templatefile("${path.module}/values.yaml", {
    cluster_name = var.cluster_name
    aws_region   = var.aws_region
    log_retention_days = var.log_retention_days
  })]

  set = [
    {
       name  = "serviceAccount.name"
       value = "fluent-bit"
    },
    {
      name  = "clusterName"
      value = var.cluster_name
    },
    {
      name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
      value = try(aws_iam_role.fluent-bit.arn,null)
    }
  ]
}
