output "project_id" {
  value = var.project
}

output "location" {
  value = google_filestore_instance.default.location
}

output "ip_address" {
  value = google_filestore_instance.default.networks[0].ip_addresses
}

output "tier" {
  value = google_filestore_instance.default.tier
}

output "capacity_gb" {
  value = google_filestore_instance.default.file_shares[0].capacity_gb
}

output "id" {
  value = google_filestore_instance.default
}