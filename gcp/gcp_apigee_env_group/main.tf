resource "google_apigee_envgroup" "default" {
  org_id    = var.org_id
  name      = var.name
  hostnames = var.hostnames
}

resource "google_apigee_envgroup_attachment" "default" {
  for_each = toset(var.env_ids)

  environment = each.key
  envgroup_id = google_apigee_envgroup.default.id
}
