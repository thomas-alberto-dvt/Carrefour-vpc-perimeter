output "id" {
  value = (var.region == ""
    ? google_compute_ssl_certificate.default[0].id
    : google_compute_region_ssl_certificate.default[0].id
  )
}

output "certificate_id" {
  value = (var.region == ""
    ? google_compute_ssl_certificate.default[0].certificate_id
    : google_compute_region_ssl_certificate.default[0].certificate_id
  )
}

output "self_link" {
  value = (var.region == ""
    ? google_compute_ssl_certificate.default[0].self_link
    : google_compute_region_ssl_certificate.default[0].self_link
  )
}
