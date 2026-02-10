locals {
  trigger_http                 = length(var.event_trigger) > 0 ? false : var.trigger_http
  https_trigger_security_level = var.https_trigger_security_level ? "SECURE_ALWAYS" : "SECURE_OPTIONAL"
}

resource "google_cloudfunctions_function" "function" {
  project = var.project
  region  = var.region
  name    = var.name
  runtime = var.runtime

  description           = var.description
  labels                = var.labels
  environment_variables = var.environment_variables
  available_memory_mb   = var.available_memory_mb
  entry_point           = var.entry_point
  timeout               = var.timeout

  dynamic "event_trigger" {
    for_each = !local.trigger_http ? [true] : []

    content {
      event_type = var.event_trigger.event_type
      resource   = var.event_trigger.resource

      failure_policy {
        retry = var.event_trigger.retry
      }
    }
  }

  trigger_http                 = local.trigger_http ? true : null
  https_trigger_security_level = local.trigger_http ? local.https_trigger_security_level : null

  service_account_email = var.service_account_email

  ingress_settings              = var.ingress_settings # ALLOW_ALL, ALLOW_INTERNAL_AND_GCLB and ALLOW_INTERNAL_ONLY
  vpc_connector                 = var.vpc_connector == "" ? null : var.vpc_connector
  vpc_connector_egress_settings = var.vpc_connector_egress_settings == "" ? null : var.vpc_connector_egress_settings # ALL_TRAFFIC and PRIVATE_RANGES_ONLY

  source_archive_bucket = var.source_archive_bucket
  source_archive_object = var.source_archive_object

  min_instances = var.min_instances
  max_instances = var.max_instances

  dynamic "secret_environment_variables" {
    for_each = var.secret_env_vars

    content {
      key     = secret_environment_variables.key
      secret  = secret_environment_variables.value.secret_key
      version = secret_environment_variables.value.secret_version
    }
  }

  dynamic "secret_volumes" {
    for_each = var.secret_volume_mounts

    content {
      secret     = secret_volumes.value.secret_key
      mount_path = secret_volumes.value.secret_mount_path

      versions {
        path    = secret_volumes.value.secret_mount_name
        version = secret_volumes.value.secret_version
      }
    }
  }
}
