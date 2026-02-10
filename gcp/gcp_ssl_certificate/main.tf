locals {
  name        = var.name != "" ? var.name : null
  name_prefix = var.name == "" ? var.name_prefix : null
  description = coalesce(var.description, "${title(var.name)} Certificate", "${title(var.name_prefix)} Certificate")
}

resource "google_compute_region_ssl_certificate" "default" {
  count = var.region != "" ? 1 : 0

  project     = var.project
  region      = var.region
  name        = local.name
  name_prefix = local.name_prefix
  description = local.description

  certificate = var.certificate
  private_key = var.private_key
}

resource "google_compute_ssl_certificate" "default" {
  count = var.region == "" ? 1 : 0

  project     = var.project
  name        = local.name
  name_prefix = local.name_prefix
  description = local.description

  certificate = var.certificate
  private_key = var.private_key
}
