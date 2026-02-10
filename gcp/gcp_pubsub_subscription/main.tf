locals {
  message_retention_duration = (var.message_retention_duration > 604800
    ? 604800
    : (var.message_retention_duration < 600
      ? 600
      : var.message_retention_duration
    )
  )
}

resource "google_pubsub_subscription" "default" {
  project = var.project

  name   = var.name
  topic  = var.topic
  labels = var.labels

  ack_deadline_seconds         = max(10, min(600, var.ack_deadline_seconds))
  message_retention_duration   = var.message_retention_duration > 0 ? "${local.message_retention_duration}s" : null
  retain_acked_messages        = var.retain_acked_messages
  filter                       = var.filter
  enable_message_ordering      = var.enable_message_ordering
  enable_exactly_once_delivery = var.enable_exactly_once_delivery

  dynamic "bigquery_config" {
    for_each = length(var.bigquery_config) > 0 ? [true] : []

    content {
      table                 = var.bigquery_config.table
      use_topic_schema      = try(var.bigquery_config.use_topic_schema, false)
      use_table_schema      = try(var.bigquery_config.use_table_schema, false)
      write_metadata        = try(var.bigquery_config.write_metadata, false)
      drop_unknown_fields   = try(var.bigquery_config.drop_unknown_fields, false)
      service_account_email = try(var.bigquery_config.service_account_email, "")
    }
  }

  dynamic "cloud_storage_config" {
    for_each = length(var.cloud_storage_config) > 0 ? [true] : []

    content {
      bucket          = var.cloud_storage_config.bucket
      filename_prefix = try(var.cloud_storage_config.filename_prefix, null)
      filename_suffix = try(var.cloud_storage_config.filename_suffix, null)
      max_duration = (try(var.cloud_storage_config.max_duration, -1) >= 0
        ? "${max(60, min(600, var.cloud_storage_config.max_duration))}s"
        : null
      )
      max_bytes = try(var.cloud_storage_config.max_bytes, null)

      avro_config {
        write_metadata = try(var.cloud_storage_config.write_metadata, false)
      }
    }
  }

  dynamic "push_config" {
    for_each = length(var.push_config) > 0 ? [true] : []

    content {
      push_endpoint = var.push_config.push_endpoint
      attributes    = try(var.push_config.attributes, {})

      no_wrapper {
        write_metadata = try(var.push_config.write_metadata, false)
      }

      dynamic "oidc_token" {
        for_each = try(var.push_config.service_account_email, "") != "" ? [true] : []

        content {
          service_account_email = var.push_config.service_account_email
          audience              = try(var.push_config.audience, null)
        }
      }
    }
  }

  expiration_policy {
    ttl = var.expiration_policy_ttl > 0 ? "${max(86400, min(var.expiration_policy_ttl, 2678400))}s" : ""
  }

  dynamic "dead_letter_policy" {
    for_each = try(var.dead_letter_policy.dead_letter_topic, "") != "" ? [true] : []

    content {
      dead_letter_topic = (try(var.dead_letter_policy.dead_letter_topic, "") != ""
        ? (length(regexall("^projects/.{1,}/topics/.{1,}$", var.dead_letter_policy.dead_letter_topic)) > 0
          ? var.dead_letter_policy.dead_letter_topic
          : "projects/${var.project}/topics/${var.dead_letter_policy.dead_letter_topic}"
        )
        : null
      )
      max_delivery_attempts = try(var.dead_letter_policy.max_delivery_attempts, 5)
    }
  }

  dynamic "retry_policy" {
    for_each = length(var.retry_policy) > 0 ? [true] : []

    content {
      minimum_backoff = (try(var.retry_policy.minimum_backoff, -1) > -1
        ? "${max(0, min(600, var.retry_policy.minimum_backoff))}s"
        : null
      )
      maximum_backoff = (try(var.retry_policy.maximum_backoff, -1) > -1
        ? "${max(0, min(600, var.retry_policy.maximum_backoff))}s"
        : null
      )
    }
  }
}
