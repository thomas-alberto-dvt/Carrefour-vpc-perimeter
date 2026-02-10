output "self_link" {
  value = google_compute_managed_ssl_certificate.default.self_link
}

output "id" {
  value = google_compute_managed_ssl_certificate.default.id
}

output "certificate_id" {
  value = google_compute_managed_ssl_certificate.default.certificate_id
}

output "subject_alternative_names" {
  value = google_compute_managed_ssl_certificate.default.subject_alternative_names
}

output "expire_time" {
  value = google_compute_managed_ssl_certificate.default.expire_time
}
