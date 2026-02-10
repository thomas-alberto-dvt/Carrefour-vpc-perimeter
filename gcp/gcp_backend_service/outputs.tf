output "name" {
  value = (
    local.regional
    ? google_compute_region_backend_service.default_backend[0].name
    : google_compute_backend_service.default_backend[0].name
  )
}

output "id" {
  value = (
    local.regional
    ? google_compute_region_backend_service.default_backend[0].id
    : google_compute_backend_service.default_backend[0].id
  )
}

output "path_matcher" {
  value = (
    local.regional
    ? "${google_compute_region_backend_service.default_backend[0].name}-path-matcher"
    : "${google_compute_backend_service.default_backend[0].name}-path-matcher"
  )
}

output "self_link" {
  value = (
    local.regional
    ? google_compute_region_backend_service.default_backend[0].self_link
    : google_compute_backend_service.default_backend[0].self_link
  )
}
