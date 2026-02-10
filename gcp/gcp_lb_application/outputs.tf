output "id" {
  value = local.global ? google_compute_global_forwarding_rule.default[0].id : google_compute_forwarding_rule.default[0].id
}

output "backends_id" {
  value = [for key, backend in var.backend_services : module.backend_service[key].id]
}

output "target_proxy_id" {
  value = local.target_proxy_id
}
