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

  deletion_protection = var.deletion_protection

  name = var.name

  binary_authorization {
    use_default = var.binary_authorization
  }

  labels         = var.job_labels
  annotations    = var.job_annotations
  client         = var.client
  client_version = var.client_version
  launch_stage   = var.launch_stage

  template {
    labels      = var.template_labels
    annotations = var.template_annotations

    parallelism = var.parallelism
    task_count  = var.task_count

    template {
      service_account       = var.service_account_name
      execution_environment = var.execution_environment
      # encryption_key        = var.encryption_key
      timeout     = var.timeout
      max_retries = var.max_retries

      dynamic "vpc_access" {
        for_each = var.vpc_access_connector != "" || length(var.network_interfaces) > 0 ? [true] : []

        content {
          connector = length(var.network_interfaces) == 0 ? local.vpc_access_connector : null
          egress    = var.vpc_access_egress

          dynamic "network_interfaces" {
            for_each = var.network_interfaces

            content {
              network    = network_interfaces.value.network
              subnetwork = network_interfaces.value.subnetwork
              tags       = network_interfaces.value.tags
            }
          }
        }
      }
      dynamic "containers" {
        for_each = var.containers

        content {
          name        = containers.key
          image       = containers.value.image
          command     = try(containers.value.command, [])
          args        = try(containers.value.args, [])
          working_dir = try(containers.valid.working_dir, null)

          resources {
            limits = try(containers.value.limits, { cpu = "1000m", memory = "512Mi" })
          }

          dynamic "env" {
            for_each = try(containers.value.env_vars, {})

            content {
              name  = env.key
              value = env.value
            }
          }

          dynamic "env" {
            for_each = try(containers.value.secret_env_vars, {})

            content {
              name = env.key
              value_source {
                secret_key_ref {
                  secret  = env.value.secret_name
                  version = try(env.value.secret_version, "latest")
                }
              }
            }
          }

          ports {
            name           = try(containers.value.ports.name, "http1")
            container_port = try(containers.value.ports.port, 8080)
          }

          dynamic "volume_mounts" {
            for_each = try(containers.value.secret_volumes, {})

            content {
              name       = replace("${containers.key}-${volume_mounts.key}", "/[^a-zA-Z0-9-_\\-]/", "-")
              mount_path = volume_mounts.value.mount_path
            }
          }

          dynamic "volume_mounts" {
            for_each = try(containers.value.memory_volumes, {})

            content {
              name       = replace("${containers.key}-${volume_mounts.key}", "/[^a-zA-Z0-9-_\\-]/", "-")
              mount_path = volume_mounts.value.mount_path
            }
          }

          dynamic "volume_mounts" {
            for_each = try(containers.value.gcs_volumes, {})

            content {
              name       = replace("${containers.key}-${volume_mounts.key}", "/[^a-zA-Z0-9-_\\-]/", "-")
              mount_path = volume_mounts.value.mount_path
            }
          }

          dynamic "volume_mounts" {
            for_each = try(containers.value.nfs_volumes, {})

            content {
              name       = replace("${containers.key}-${volume_mounts.key}", "/[^a-zA-Z0-9-_\\-]/", "-")
              mount_path = volume_mounts.value.mount_path
            }
          }
        }
      }
      dynamic "volumes" {
        for_each = toset(flatten([
          for c, c_data in var.containers : [
            for v, v_data in try(c_data.secret_volumes, {}) : merge(v_data, { volume_name = "${c}-${v}" })
        ]]))

        content {
          name = replace(volumes.value.volume_name, "/[^a-zA-Z0-9-_\\-]/", "-")

          secret {
            secret       = volumes.value.secret_name
            default_mode = try(parseint(tostring(volumes.value.secret_mount_mode), 8), parseint("0444", 8))

            items {
              path    = volumes.value.mount_name
              version = try(volumes.value.secret_version, "latest")
              mode    = try(parseint(tostring(volumes.value.secret_mount_mode), 8), parseint("0444", 8))
            }
          }
        }
      }

      dynamic "volumes" {
        for_each = toset(flatten([
          for c, c_data in var.containers : [
            for v, v_data in try(c_data.memory_volumes, {}) : merge(v_data, { volume_name = "${c}-${v}" })
        ]]))

        content {
          name = replace(volumes.value.volume_name, "/[^a-zA-Z0-9-_\\-]/", "-")

          empty_dir {
            medium     = try(volumes.value.medium, "MEMORY")
            size_limit = try(volumes.value.volume_size, 0) > 0 ? "${volumes.value.volume_size}Mi" : null
          }
        }
      }

      dynamic "volumes" {
        for_each = toset(flatten([
          for c, c_data in var.containers : [
            for v, v_data in try(c_data.gcs_volumes, {}) : merge(v_data, { volume_name = "${c}-${v}" })
        ]]))

        content {
          name = replace(volumes.value.volume_name, "/[^a-zA-Z0-9-_\\-]/", "-")

          gcs {
            bucket        = volumes.value.bucket_name
            read_only     = try(volumes.value.read_only, false)
            mount_options = try(volumes.value.mount_options, [])
          }
        }
      }

      dynamic "volumes" {
        for_each = toset(flatten([
          for c, c_data in var.containers : [
            for v, v_data in try(c_data.nfs_volumes, {}) : merge(v_data, { volume_name = "${c}-${v}" })
        ]]))

        content {
          name = replace(volumes.value.volume_name, "/[^a-zA-Z0-9-_\\-]/", "-")

          nfs {
            server    = volumes.value.nfs_server
            path      = volumes.value.nfs_path
            read_only = try(volumes.value.read_only, false)
          }
        }
      }
    }
  }
}
