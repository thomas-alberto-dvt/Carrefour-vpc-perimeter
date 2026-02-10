output "name" {
  value = google_compute_backend_bucket.default_backend.name
}

output "id" {
  value = google_compute_backend_bucket.default_backend.id
}

output "path_matcher" {
  value = "${google_compute_backend_bucket.default_backend.name}-path-matcher"
}

output "self_link" {
  value = google_compute_backend_bucket.default_backend.self_link
}
