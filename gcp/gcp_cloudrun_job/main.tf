locals {
  service_account_name = var.service_account_name == "" ? null : var.service_account_name
  vpc_access_connector = (length(regexall("^projects/.{1,}/locations/${var.region}/connectors/.{1,}$", var.vpc_access_connector)) > 0
    ? var.vpc_access_connector
    : "projects/${var.project}/locations/${var.region}/connectors/${var.vpc_access_connector}"
  )
}

####################################
# Cloud Run job definition section #
####################################

resource "google_cloud_run_v2_job" "default" {
  provider = google-beta

  project  = var.project
  location = var.region
  name     = var.name
  labels   = var.job_labels

  template {
    labels      = var.template_labels
    parallelism = var.parallelism
    task_count  = var.task_count

    template {
      service_account       = local.service_account_name
      execution_environment = var.cloud_run_gen
      timeout               = try("${var.timeout_seconds}s", null)
      max_retries           = var.max_retries

      containers {
        image   = var.image
        command = var.container_command
        args    = var.argument

        working_dir = var.working_dir != "" ? var.working_dir : null

        dynamic "env" {
          for_each = var.env_vars

          content {
            name  = env.key
            value = env.value
          }
        }

        dynamic "env" {
          for_each = var.secret_env_vars

          content {
            name = env.key
            value_source {
              secret_key_ref {
                secret  = env.value.secret_key
                version = try(env.value.secret_version, "latest")
              }
            }
          }
        }

        resources {
          limits = var.resource_limits
        }

        ports {
          name           = var.ports.name
          container_port = var.ports.port
        }

        dynamic "volume_mounts" {
          for_each = var.secret_volume_mounts

          content {
            name       = replace(volume_mounts.key, "/[^a-zA-Z0-9-_\\-]/", "_")
            mount_path = volume_mounts.value.secret_mount_path
          }
        }

        dynamic "volume_mounts" {
          for_each = try(var.gcs_volumes, {})

          content {
            name       = replace("${volume_mounts.key}", "/[^a-zA-Z0-9-_\\-]/", "-")
            mount_path = volume_mounts.value.mount_path
          }
        }
      }

      dynamic "volumes" {
        for_each = var.secret_volume_mounts

        content {
          name = replace(volumes.key, "/[^a-zA-Z0-9-_\\-]/", "_")
          secret {
            secret = volumes.value.secret_key
            # default_mode = try(volumes.value.secret_mount_mode, "0644")
            items {
              version = try(volumes.value.secret_version, "latest")
              path    = volumes.value.secret_mount_name
              mode    = try(parseint(tostring(volumes.value.secret_mount_mode), 8), 0)
            }
          }
        }
      }

      dynamic "volumes" {
        for_each = try(var.gcs_volumes)

        content {
          name = replace(volumes.key, "/[^a-zA-Z0-9-_\\-]/", "-")

          gcs {
            bucket        = volumes.value.bucket_name
            read_only     = try(volumes.value.read_only, false)
            mount_options = try(volumes.value.mount_options, [])
          }
        }
      }

      dynamic "vpc_access" {
        for_each = var.vpc_access_connector != "" ? [true] : []

        content {
          connector = local.vpc_access_connector
          egress    = var.vpc_access_egress
        }
      }
    }
  }
}
