locals {
  certificate_id = (var.certificate_id == ""
    ? google_certificate_manager_certificate.default[0].id
    : ((length(regexall("^projects/${var.project}/locations/.{1,}/certificates/.{1,}$", var.certificate_id))) == 0
      ? "projects/${var.project}/locations/${var.region}/certificates/${var.certificate_id}"
      : var.certificate_id
    )
  )

  primary = upper(var.matcher) == "PRIMARY"
  managed = "${var.pem_certificate}${var.pem_private_key}" == ""
}

resource "google_certificate_manager_certificate" "default" {
  count = var.certificate_id == "" ? 1 : 0

  project     = var.project
  location    = var.region
  name        = var.name
  description = coalesce(var.description, length(var.domains) == 1 ? var.domains[0] : null, "Certificate")
  labels      = var.labels

  scope = var.scope

  dynamic "self_managed" {
    for_each = !local.managed ? [true] : []

    content {
      pem_certificate = var.pem_certificate
      pem_private_key = var.pem_private_key
    }
  }

  dynamic "managed" {
    for_each = local.managed ? [true] : []

    content {
      domains = var.domains
    }
  }
}

resource "google_certificate_manager_certificate_map_entry" "default" {
  count = var.map_entry ? 1 : 0

  project     = var.project
  name        = "${var.name}-map-entry"
  description = "${coalesce(var.description, length(var.domains) == 1 ? var.domains[0] : null, "Certificate")} map entry"
  labels      = var.labels

  map      = var.map_name
  matcher  = local.primary ? "PRIMARY" : null
  hostname = !local.primary && length(var.domains) > 0 ? var.domains[0] : null

  certificates = [local.certificate_id]

  depends_on = [
    google_certificate_manager_certificate.default
  ]
}
