resource "google_dataplex_asset" "asset" {
  project       = var.project
  dataplex_zone = var.dataplex_zone
  name          = var.name
  location      = var.location
  lake          = var.lake
  description   = var.description
  display_name  = var.display_name
  labels        = var.labels

  discovery_spec {
    enabled          = var.discovery_spec.enabled
    exclude_patterns = try(var.discovery_spec.exclude_patterns, [])
    include_patterns = try(var.discovery_spec.include_patterns, [])
    schedule         = try(var.discovery_spec.schedule, "")

    csv_options {
      delimiter              = try(var.discovery_spec.csv_options.delimiter, ",")
      disable_type_inference = try(var.discovery_spec.csv_options.disable_type_inference, true)
      encoding               = try(var.discovery_spec.csv_options.encoding, "UTF-8")
      header_rows            = try(var.discovery_spec.csv_options.header_rows, 0)
    }

    json_options {
      disable_type_inference = try(var.discovery_spec.json_options.disable_type_inference, true)
      encoding               = try(var.discovery_spec.json_options.encoding, "UTF-8")
    }
  }

  resource_spec {
    type             = var.resource_spec.type
    name             = try(var.resource_spec.name, "")
    read_access_mode = try(var.resource_spec.read_access_mode, "")
  }

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}
