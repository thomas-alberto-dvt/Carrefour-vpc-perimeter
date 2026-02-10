output "id" {
  value = var.global_ip ? google_compute_global_address.global_address.0.id : google_compute_address.address.0.id
}

output "self_link" {
  value = var.global_ip ? google_compute_global_address.global_address.0.self_link : google_compute_address.address.0.self_link
}

output "name" {
  value = var.global_ip ? google_compute_global_address.global_address.0.name : google_compute_address.address.0.name
}

output "address" {
  value = var.global_ip ? google_compute_global_address.global_address.0.address : google_compute_address.address.0.address
} 
