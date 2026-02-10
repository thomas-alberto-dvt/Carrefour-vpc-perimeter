output "id" {
  value = google_compute_network.vpc_network.id
}

output "gateway_ipv4" {
  value = google_compute_network.vpc_network.gateway_ipv4
}

output "self_link" {
  value = google_compute_network.vpc_network.self_link
}
