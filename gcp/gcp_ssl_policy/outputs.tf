output "self_link" {
  value = (
    local.regional
    ? google_compute_region_ssl_policy.default[0].self_link
    : google_compute_ssl_policy.default[0].self_link
  )
}

output "id" {
  value = (
    local.regional
    ? google_compute_region_ssl_policy.default[0].id
    : google_compute_ssl_policy.default[0].id
  )
}

output "enabled_features" {
  value = (
    local.regional
    ? google_compute_region_ssl_policy.default[0].enabled_features
    : google_compute_ssl_policy.default[0].enabled_features
  )
}

output "fingerprint" {
  value = (
    local.regional
    ? google_compute_region_ssl_policy.default[0].fingerprint
    : google_compute_ssl_policy.default[0].fingerprint
  )
}
