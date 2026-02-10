output "id" {
  value = google_compute_forwarding_rule.default.id
}

output "backends_id" {
  value = module.backend_service.id
}
