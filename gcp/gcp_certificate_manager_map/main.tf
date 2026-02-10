resource "google_certificate_manager_certificate_map" "default" {
  project     = var.project
  name        = var.name
  description = var.description
  labels      = var.labels
}
