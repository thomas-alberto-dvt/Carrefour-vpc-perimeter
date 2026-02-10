resource "google_cloud_scheduler_job" "job" {
  project          = var.project
  region           = var.region
  name             = var.name
  description      = var.description
  schedule         = var.schedule
  time_zone        = var.time_zone
  paused           = var.paused
  attempt_deadline = try("${var.attempt_deadline}s", null)

  dynamic "retry_config" {
    for_each = length(var.retry_config) > 0 ? [true] : []

    content {
      retry_count          = try(var.retry_config.retry_count, null)
      max_retry_duration   = try("${var.retry_config.max_retry_duration}s", null)
      min_backoff_duration = try("${var.retry_config.min_backoff_duration}s", null)
      max_backoff_duration = try("${var.retry_config.max_backoff_duration}s", null)
      max_doublings        = try(var.retry_config.max_doublings, null)
    }
  }

  dynamic "pubsub_target" {
    for_each = length(var.pubsub_target) > 0 ? [true] : []

    content {
      topic_name = var.pubsub_target.topic_name
      data       = try(base64encode(var.pubsub_target.data), null)
      attributes = try(var.pubsub_target.attributes, null)
    }
  }

  dynamic "http_target" {
    for_each = length(var.http_target) > 0 ? [true] : []

    content {
      uri         = var.http_target.uri
      http_method = try(var.http_target.http_method, null)
      body        = contains(["POST", "PUT", "PATCH"], try(var.http_target.http_method, "")) ? try(base64encode(var.http_target.body), null) : null
      headers     = try(var.http_target.headers, null)

      dynamic "oauth_token" {
        for_each = length(try(var.http_target.oauth_token, {})) > 0 ? [true] : []

        content {
          service_account_email = var.http_target.oauth_token.service_account_email
          scope                 = try(var.http_target.oauth_token.scope, null)
        }
      }

      dynamic "oidc_token" {
        for_each = length(try(var.http_target.oidc_token, {})) > 0 ? [true] : []

        content {
          service_account_email = var.http_target.oidc_token.service_account_email
          audience              = try(var.http_target.oidc_token.audience, null)
        }
      }
    }
  }
}
