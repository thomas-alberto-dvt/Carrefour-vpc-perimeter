resource "google_apigee_environment_keyvaluemaps" "default" {
  name   = var.name
  env_id = var.env_id
}

resource "google_apigee_environment_keyvaluemaps_entries" "default" {
  for_each = var.key_value_map

  env_keyvaluemap_id = google_apigee_environment_keyvaluemaps.default.id
  name               = each.key
  value              = each.value
}
