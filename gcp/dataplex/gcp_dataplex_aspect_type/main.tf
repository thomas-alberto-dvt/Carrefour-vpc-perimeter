resource "google_dataplex_aspect_type" "aspect_type" {
  project           = var.project
  aspect_type_id    = var.aspect_type_id
  location          = var.location
  description       = var.description
  display_name      = var.display_name
  labels            = var.labels
  metadata_template = var.metadata_template

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}


