locals {
  service_account_name = var.service_account_name == "" ? null : var.service_account_name
  vpc_access_connector = (length(regexall("^projects/.{1,}/locations/${var.region}/connectors/.{1,}$", var.vpc_access_connector)) > 0
    ? var.vpc_access_connector
    : "projects/${var.project}/locations/${var.region}/connectors/${var.vpc_access_connector}"
  )
}

########################################
# Cloud Run service definition section #
########################################
resource "google_cloud_run_v2_service" "default" {
  provider = google-beta

  project  = var.project
  location = var.region

  deletion_protection = var.deletion_protection

  name        = var.name
  description = var.description

  # custom_audiences = []
  binary_authorization {
    use_default = var.binary_authorization
  }

  labels         = var.service_labels
  annotations    = var.service_annotations
  client         = var.client
  client_version = var.client_version
  launch_stage   = var.launch_stage


  ingress              = var.ingress
  iap_enabled          = var.iap_enabled
  default_uri_disabled = var.default_uri_disabled
  invoker_iam_disabled = var.invoker_iam_disabled

  scaling {
    min_instance_count    = max(var.scaling.min_instance_count, 0)
    scaling_mode          = var.scaling.scaling_mode
    manual_instance_count = max(var.scaling.manual_instance_count, 0)
  }

  template {
    revision    = var.revision == "" ? null : var.revision
    labels      = var.template_labels
    annotations = var.template_annotations

    service_account       = var.service_account_name
    execution_environment = var.execution_environment
    # encryption_key        = var.encryption_key

    timeout                          = var.timeout
    session_affinity                 = var.session_affinity
    max_instance_request_concurrency = var.max_instance_request_concurrency

    scaling {
      min_instance_count = var.min_scale
      max_instance_count = var.max_scale
    }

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
          limits            = try(containers.value.limits, { cpu = "1000m", memory = "512Mi" })
          cpu_idle          = try(containers.value.cpu_idle, true)
          startup_cpu_boost = try(containers.value.startup_cpu_boost, false)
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

        dynamic "ports" {
          for_each = containers.key == keys(var.containers)[0] ? [true] : []

          content {
            name           = try(containers.value.ports.name, "http1")
            container_port = try(containers.value.ports.port, 8080)
          }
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

        dynamic "startup_probe" {
          for_each = length(containers.value.startup_probe) > 0 ? [containers.value.startup_probe] : []

          content {
            initial_delay_seconds = try(startup_probe.value.initial_delay_seconds, 0)
            timeout_seconds       = try(startup_probe.value.timeout_seconds, 1)
            period_seconds        = try(startup_probe.value.period_seconds, 10)
            failure_threshold     = try(startup_probe.value.failure_threshold, 3)

            dynamic "http_get" {
              for_each = length(try(startup_probe.value.http_get, {})) > 0 ? [true] : []

              content {
                path = try(startup_probe.value.http_get.path, "/")
                port = try(startup_probe.value.http_get.port, null)

                dynamic "http_headers" {
                  for_each = try(startup_probe.value.http_get.http_headers, [])

                  content {
                    name  = http_headers.value.name
                    value = http_headers.value.value
                  }
                }
              }
            }

            dynamic "tcp_socket" {
              for_each = length(try(startup_probe.value.tcp_socket, {})) > 0 && length(try(startup_probe.value.http_get, {})) == 0 ? [true] : []

              content {
                port = try(startup_probe.value.tcp_socket.port, containers.value.ports.port)
              }
            }

            dynamic "grpc" {
              for_each = length(try(startup_probe.value.grpc, {})) > 0 ? [true] : []

              content {
                port    = try(startup_probe.value.grpc.port, null)
                service = try(startup_probe.value.grpc.service, null)
              }
            }
          }
        }

        dynamic "liveness_probe" {
          for_each = length(containers.value.liveness_probe) > 0 ? [containers.value.liveness_probe] : []

          content {
            initial_delay_seconds = try(liveness_probe.value.initial_delay_seconds, 0)
            timeout_seconds       = try(liveness_probe.value.timeout_seconds, 1)
            period_seconds        = try(liveness_probe.value.period_seconds, 10)
            failure_threshold     = try(liveness_probe.value.failure_threshold, 3)

            dynamic "http_get" {
              for_each = length(try(liveness_probe.value.http_get, {})) > 0 ? [true] : []

              content {
                path = try(liveness_probe.value.http_get.path, "/")
                port = try(liveness_probe.value.http_get.port, null)

                dynamic "http_headers" {
                  for_each = try(liveness_probe.value.http_get.http_headers, [])

                  content {
                    name  = http_headers.value.name
                    value = http_headers.value.value
                  }
                }
              }
            }

            dynamic "tcp_socket" {
              for_each = length(try(liveness_probe.value.tcp_socket, {})) > 0 ? [true] : []

              content {
                port = try(liveness_probe.value.tcp_socket.port, containers.value.ports.port)
              }
            }

            dynamic "grpc" {
              for_each = length(try(liveness_probe.value.grpc, {})) > 0 ? [true] : []

              content {
                port    = try(liveness_probe.value.grpc.port, null)
                service = try(liveness_probe.value.grpc.service, null)
              }
            }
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

  dynamic "traffic" {
    for_each = var.traffic

    content {
      type     = try(traffic.value.revision, "") == "" ? "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST" : "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
      revision = try(traffic.value.revision, "") == "" ? null : traffic.value.revision
      percent  = try(traffic.value.percent, 100)
    }
  }
}
