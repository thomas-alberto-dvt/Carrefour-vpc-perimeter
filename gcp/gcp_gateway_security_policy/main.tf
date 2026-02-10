resource "google_network_security_gateway_security_policy" "gateway_security_policy" {
  provider              = google-beta
  project               = var.project
  name                  = var.name
  location              = var.region
  description           = var.description
  tls_inspection_policy = try(var.tls_inspection_policy, "")
}
