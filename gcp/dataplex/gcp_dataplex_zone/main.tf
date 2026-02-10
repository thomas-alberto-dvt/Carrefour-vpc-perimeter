resource "google_dataplex_zone" "zone" {
  project      = var.project
  lake         = var.lake
  location     = var.location
  name         = var.name
  type         = var.type
  description  = var.description
  display_name = var.display_name
  labels       = var.labels


  resource_spec {
    location_type = var.resource_spec.location_type
  }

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

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}



