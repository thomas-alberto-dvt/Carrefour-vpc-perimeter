locals {
  expiration_time          = var.expiration_time > 0 ? var.expiration_time : null
  require_partition_filter = var.require_partition_filter || try(var.time_partitioning.require_partition_filter, false)
}

resource "google_bigquery_table" "table" {
  project = var.project

  dataset_id    = var.dataset_id
  table_id      = var.table_id
  description   = var.description
  friendly_name = var.friendly_name
  labels        = var.labels

  expiration_time     = local.expiration_time
  clustering          = length(var.clustering) < 6 ? var.clustering : slice(var.clustering, 0, 4)
  deletion_protection = var.deletion_protection

  schema = var.schema != "" ? var.schema : null

  dynamic "encryption_configuration" {
    for_each = length(var.encryption_configuration) > 0 ? [true] : []

    content {
      kms_key_name = var.encryption_configuration.kms_key_name
    }
  }

  require_partition_filter = local.require_partition_filter

  dynamic "time_partitioning" {
    for_each = length(var.time_partitioning) > 0 ? [true] : []

    content {
      type          = var.time_partitioning.type
      expiration_ms = try(var.time_partitioning.expiration_ms, null)
      field         = try(var.time_partitioning.field, null)
      # require_partition_filter is deprecated and will be removed in a future major release. Use the top level field with the same name instead
      # require_partition_filter = try(var.time_partitioning.require_partition_filter, false)
    }
  }

  dynamic "range_partitioning" {
    for_each = length(var.range_partitioning) > 0 ? [true] : []

    content {
      field = var.range_partitioning.field

      range {
        start    = var.range_partitioning.range.start
        end      = var.range_partitioning.range.end
        interval = var.range_partitioning.range.interval
      }
    }
  }

  # view {
  #   query          = var.view.query
  #   use_legacy_sql = try(var.view.use_legacy_sql, true)
  # }

  dynamic "view" {
    for_each = length(var.view) > 0 ? [true] : []

    content {
      query          = var.view.query
      use_legacy_sql = try(var.view.use_legacy_sql, true)
    }
  }

  dynamic "materialized_view" {
    for_each = length(var.materialized_view) > 0 ? [true] : []

    content {
      query               = var.materialized_view.query
      enable_refresh      = try(var.materialized_view.enable_refresh, true)
      refresh_interval_ms = try(var.materialized_view.refresh_interval_ms, 1800000)
    }
  }

  lifecycle {
    ignore_changes = [
      view[0].query,
      materialized_view[0].query
    ]
  }
}
