locals {
  expiration_time          = var.expiration_time > 0 ? var.expiration_time : (length(var.external_data_configuration) > 0 ? 2524603200000 : null)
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
  max_staleness       = var.max_staleness != "" ? var.max_staleness : null
  deletion_protection = var.deletion_protection

  schema = var.schema != "" ? var.schema : null

  dynamic "external_data_configuration" {
    for_each = length(var.external_data_configuration) > 0 ? [true] : []

    content {
      autodetect    = try(var.external_data_configuration.autodetect, true)
      compression   = try(var.external_data_configuration.compression, "NONE")
      connection_id = try(var.external_data_configuration.connection_id, "")

      ignore_unknown_values     = try(var.external_data_configuration.ignore_unknown_values, false)
      max_bad_records           = try(var.external_data_configuration.max_bad_records, 0)
      schema                    = try(var.external_data_configuration.schema, null)
      source_format             = var.external_data_configuration.source_format
      source_uris               = try(var.external_data_configuration.source_uris, [])
      reference_file_schema_uri = try(var.external_data_configuration.reference_file_schema_uri, "")
      metadata_cache_mode       = try(var.external_data_configuration.metadata_cache_mode, "")

      dynamic "csv_options" {
        for_each = var.external_data_configuration.source_format == "CSV" && length(var.csv_options) > 0 ? [true] : []

        content {
          quote                 = try(var.csv_options.quote, "\"")
          allow_jagged_rows     = try(var.csv_options.allow_jagged_rows, false)
          allow_quoted_newlines = try(var.csv_options.allow_quoted_newlines, false)
          encoding              = try(var.csv_options.encoding, "UTF-8")
          field_delimiter       = try(var.csv_options.field_delimiter, ",")
          skip_leading_rows     = try(var.csv_options.skip_leading_rows, 0)
        }
      }

      dynamic "json_options" {
        for_each = var.external_data_configuration.source_format == "JSON" ? [true] : []

        content {
          encoding = try(var.csv_options.encoding, "json_options-8")
        }
      }

      dynamic "google_sheets_options" {
        for_each = var.external_data_configuration.source_format == "GOOGLE_SHEETS" && length(var.google_sheets_options) > 0 ? [true] : []

        content {
          range             = try(var.google_sheets_options.range, "")
          skip_leading_rows = try(var.google_sheets_options.skip_leading_rows, 0)
        }
      }

      dynamic "hive_partitioning_options" {
        for_each = length(var.hive_partitioning_options) > 0 ? [true] : []

        content {
          mode                     = try(var.hive_partitioning_options.mode, "")
          require_partition_filter = try(var.hive_partitioning_options.require_partition_filter, false)
          source_uri_prefix        = try(var.hive_partitioning_options.source_uri_prefix, "")
        }
      }

      dynamic "avro_options" {
        for_each = var.external_data_configuration.source_format == "AVRO" ? [true] : []

        content {
          use_avro_logical_types = try(var.avro_options.use_avro_logical_types, false)
        }
      }

      dynamic "parquet_options" {
        for_each = var.external_data_configuration.source_format == "PARQUET" ? [true] : []

        content {
          enum_as_string        = try(var.parquet_options.enum_as_string, false)
          enable_list_inference = try(var.parquet_options.enable_list_inference, false)
        }
      }
    }
  }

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
  } // External data configuration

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
}
