locals {
  regional        = var.region != ""
  profile         = length(var.custom_features) > 0 ? "CUSTOM" : upper(var.profile)
  custom_features = local.profile == "CUSTOM" ? var.custom_features : null
}

resource "google_compute_ssl_policy" "default" {
  count = local.regional ? 0 : 1

  project         = var.project
  name            = var.name        # "carrefour-TLS-12"
  description     = var.description # "Default SSL policy for Carrefour Load Balancers"
  min_tls_version = var.min_tls_version
  profile         = local.profile
  custom_features = local.custom_features
}

resource "google_compute_region_ssl_policy" "default" {
  count = local.regional ? 1 : 0

  # provider = google-beta

  project         = var.project
  name            = var.name # "carrefour-TLS-12"
  region          = var.region
  description     = var.description # "Default SSL policy for Carrefour Load Balancers"
  min_tls_version = var.min_tls_version
  profile         = local.profile
  custom_features = local.custom_features
}
