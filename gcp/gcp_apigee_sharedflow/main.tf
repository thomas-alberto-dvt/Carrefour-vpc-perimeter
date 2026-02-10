resource "google_apigee_sharedflow" "default" {
  count = var.config_bundle != "" ? 1 : 0

  name           = var.name
  org_id         = var.org_id
  config_bundle  = var.config_bundle
}

resource "google_apigee_sharedflow_deployment" "default" {
  for_each = var.deployments

  org_id          = var.org_id
  environment     = each.key
  sharedflow_id   = var.name
  revision        = each.value.revision > 0 ? each.value.revision : google_apigee_sharedflow.default[0].latest_revision_id

  service_account = each.value.service_account

  depends_on = [ google_apigee_sharedflow.default ]
}
