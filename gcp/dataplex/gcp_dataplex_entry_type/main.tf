resource "google_dataplex_entry_type" "entry_type" {
  project           = var.project
  location          = var.location
  entry_type_id     = var.entry_type_id
  display_name      = var.display_name
  description       = var.description
  type_aliases      = var.type_aliases
  platform          = var.platform
  system            = var.system
  labels            = var.labels

  dynamic "required_aspects" {
    for_each = var.required_aspects
    content {
      type = required_aspects.value.type
    }
  }

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}