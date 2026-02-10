locals {
  message_retention_duration = (var.message_retention_duration > 2678400
    ? 2678400
    : (var.message_retention_duration < 600
      ? 600
      : var.message_retention_duration
    )
  )
}

resource "google_pubsub_topic" "default" {
  project                    = var.project
  name                       = var.name
  kms_key_name               = var.kms_key_name
  labels                     = var.labels
  message_retention_duration = var.message_retention_duration > 0 ? "${local.message_retention_duration}s" : null

  dynamic "message_storage_policy" {
    for_each = length(var.allowed_persistence_regions) > 0 ? [true] : []

    content {
      allowed_persistence_regions = var.allowed_persistence_regions
    }
  }

  dynamic "schema_settings" {
    for_each = var.schema_definition != "" ? [true] : []

    content {
      schema   = google_pubsub_schema.default[0].id
      encoding = var.schema_encoding
    }
  }
}

resource "google_pubsub_schema" "default" {
  count = var.schema_definition != "" ? 1 : 0

  project    = var.project
  name       = "${var.name}-schema"
  type       = var.schema_type
  definition = var.schema_definition
}
