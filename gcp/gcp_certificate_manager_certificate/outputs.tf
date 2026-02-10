output "name" {
  value = google_certificate_manager_certificate.default[*].name
}

output "certificate_id" {
  value = google_certificate_manager_certificate.default[*].id
}

output "map_entry_id" {
  value = google_certificate_manager_certificate_map_entry.default[*].id
}
