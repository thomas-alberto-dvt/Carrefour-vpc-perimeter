resource "google_network_security_url_lists" "network_security_url_lists" {
  project     = var.project
  name        = var.name
  location    = var.region
  description = var.description
  values      = var.values
}
