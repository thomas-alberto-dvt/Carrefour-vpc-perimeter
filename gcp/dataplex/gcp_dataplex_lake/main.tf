resource "google_dataplex_lake" "lake" {
  project      = var.project
  location     = var.location
  name         = var.name
  description  = var.description
  display_name = var.display_name
  labels       = var.labels

  dynamic "metastore" {
    for_each = var.metastore.service != "" ? [var.metastore] : []
    content {
      service = metastore.value.service
    }
  }

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }

}


