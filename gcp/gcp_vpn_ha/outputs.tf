output "vpn_gateway_id" {
  value = google_compute_ha_vpn_gateway.ha_gateway[0].id
}

output "name" {
  value = google_compute_ha_vpn_gateway.ha_gateway[0].name
}

output "router" {
  value = var.router
}

output "random_secret" {
  description = "Generated secret."
  sensitive   = true
  value       = local.secret
}
