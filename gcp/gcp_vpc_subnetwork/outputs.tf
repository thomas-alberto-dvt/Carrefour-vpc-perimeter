output "id" {
  value = google_compute_subnetwork.vpc_subnetwork.id
}

output "gateway_ipv4" {
  value = google_compute_subnetwork.vpc_subnetwork.gateway_address
}

output "self_link" {
  value = google_compute_subnetwork.vpc_subnetwork.self_link
}
