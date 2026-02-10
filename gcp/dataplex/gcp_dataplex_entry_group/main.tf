resource "google_dataplex_entry_group" "entry_group" {
  project        = var.project
  location       = var.location
  entry_group_id = var.entry_group_id
  display_name   = var.display_name
  description    = var.description
  labels         = var.labels

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}