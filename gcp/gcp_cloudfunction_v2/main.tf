locals {
  repo_source = try(var.repo_source.repo_name, "") != "" ? true : false
}

resource "google_cloudfunctions2_function" "function" {
  project  = var.project
  location = var.region
  name     = var.name

  description = var.description
  labels      = var.labels

  build_config {
    runtime     = var.runtime
    entry_point = var.entry_point

    source {
      dynamic "storage_source" {
        for_each = local.repo_source ? [] : [true]

        content {
          bucket = var.storage_source.bucket
          object = var.storage_source.object
        }
      }

      dynamic "repo_source" {
        for_each = local.repo_source ? [true] : []

        content {
          project_id = var.project
          repo_name  = var.repo_source.repo_name
          tag_name   = try(var.repo_source.tag_name, "")
          commit_sha = try(var.repo_source.commit_sha, "")
          dir        = try(var.repo_source.repo_dir, "")
        }
      }
    }
  }

  service_config {
    service          = "projects/${var.project}/locations/${var.region}/services/${var.name}"
    timeout_seconds  = var.timeout_seconds
    available_memory = var.available_memory
    available_cpu    = var.available_cpu

    environment_variables            = var.environment_variables
    max_instance_request_concurrency = var.request_concurrency
    max_instance_count               = var.max_instances
    min_instance_count               = var.min_instances
    vpc_connector                    = var.vpc_connector
    vpc_connector_egress_settings    = var.vpc_connector_egress_settings
    ingress_settings                 = var.ingress_settings
    service_account_email            = var.service_account_email
    all_traffic_on_latest_revision   = true

    dynamic "secret_environment_variables" {
      for_each = var.secret_env_vars

      content {
        project_id = var.project
        key        = secret_environment_variables.key
        secret     = secret_environment_variables.value.secret_key
        version    = secret_environment_variables.value.secret_version
      }
    }

    dynamic "secret_volumes" {
      for_each = var.secret_volume_mounts

      content {
        project_id = var.project
        secret     = secret_volumes.value.secret_key
        mount_path = secret_volumes.value.secret_mount_path

        versions {
          path    = secret_volumes.value.secret_mount_name
          version = secret_volumes.value.secret_version
        }
      }
    }
  }

  dynamic "event_trigger" {
    for_each = length(try(var.event_trigger, {})) > 0 ? [true] : []

    content {
      event_type     = var.event_trigger.event_type # https://cloud.google.com/eventarc/docs/reference/supported-events
      trigger_region = coalesce(try(var.event_trigger.trigger_region, ""), var.region)
      pubsub_topic   = try(var.event_trigger.pubsub_topic, null)

      retry_policy = (try(var.event_trigger.retry, null) == null
        ? "RETRY_POLICY_UNSPECIFIED"
        : (try(event_trigger.value.retry, false)
          ? "RETRY_POLICY_RETRY"
          : "RETRY_POLICY_DO_NOT_RETRY"
        )
      )

      service_account_email = var.service_account_email

      dynamic "event_filters" {
        for_each = try(var.event_trigger.event_filters, {})

        content {
          attribute = event_filters.key
          value     = event_filters.value
        }
      }

      dynamic "event_filters" {
        for_each = try(var.event_trigger.event_filters_pattern, {})

        content {
          attribute = event_filters.key
          value     = event_filters.value
          operator  = "match-path-pattern"
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      build_config[0].source[0].storage_source[0].generation
    ]
  }
}
