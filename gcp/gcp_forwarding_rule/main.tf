resource "google_compute_forwarding_rule" "forwarding_rule" {
  name                    = var.name
  region                  = var.region
  load_balancing_scheme   = ""
  target                  = var.target
  network                 = var.network
  ip_address              = var.ip_address
  allow_psc_global_access = var.global_access
}
