resource "helm_release" "nginx-ingress-controller" {
  name       = var.helm_chart_name
  repository = var.helm_chart_repo
  chart      = var.helm_chart_release_name
   namespace        = var.namespace
   create_namespace = var.create_namespace


  set = [
    {
      name  = "service.type"
      value = "LoadBalancer"
    },
    {
      name  = "clusterName"
      value = var.cluster_name
    },
    {
      name  = "region"
      value = var.aws_region
    }
  ]

  values = [templatefile("${path.module}/values.yaml", {
    ssl_cert = var.ssl_cert
    public_subnet = join(",", var.public_subnet)
  })]

}

data "kubernetes_service" "ingress-nginx" {
  metadata {
    name = "nginx-ingress-controller"
    namespace = helm_release.nginx-ingress-controller.metadata.namespace
  }
}

output "load_balancer_hostname" {
  value = try(data.kubernetes_service.ingress-nginx.status[0].load_balancer[0].ingress[0].hostname, "")
}

