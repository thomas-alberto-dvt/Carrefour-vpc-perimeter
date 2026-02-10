resource "google_service_account" "service_account" {
  project      = var.project
  account_id   = var.account_id
  display_name = var.display_name == "" ? "${title(var.account_id)} Service Account" : var.display_name
  description  = var.description
  disabled     = var.disabled
}
