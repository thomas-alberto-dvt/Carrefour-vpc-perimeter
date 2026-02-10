output "lb_ip_address" {
  value = var.create_address ? module.lb_ip_address.0.address : var.ip_address
}

output "ssl_policy" {
  value = var.create_ssl_policy ? module.default_ssl_policy.0.id : var.ssl_policy
}

output "serverless_backend" {
  value = [for key, obj in module.serverless_backend : obj.name]
}
