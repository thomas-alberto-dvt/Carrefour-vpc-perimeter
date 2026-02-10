resource "google_network_security_gateway_security_policy_rule" "gateway_security_policy_rule" {
  provider = google-beta
  project  = var.project
  name     = var.name
  location = var.region

  gateway_security_policy = var.policy_name
  priority                = var.priority
  session_matcher         = var.session_matcher

  enabled                = var.enabled
  description            = var.description
  application_matcher    = var.application_matcher == "" ? null : var.application_matcher
  tls_inspection_enabled = var.tls_inspection_enabled
  basic_profile          = var.basic_profile
}
