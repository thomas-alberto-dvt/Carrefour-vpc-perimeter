locals {
  service_account_name = var.service_account_name == "" ? null : var.service_account_name
  vpc_access_connector = (length(regexall("^projects/.{1,}/locations/${var.region}/connectors/.{1,}$", var.vpc_access_connector)) > 0
    ? var.vpc_access_connector
    : "projects/${var.project}/locations/${var.region}/connectors/${var.vpc_access_connector}"
  )

  template_annotations_built = merge(
    {
      "autoscaling.knative.dev/minScale"         = tostring(var.min_scale)
      "autoscaling.knative.dev/maxScale"         = tostring(var.max_scale)
      "run.googleapis.com/execution-environment" = var.cloud_run_gen
      "run.googleapis.com/cloudsql-instances"    = var.cloud_sql_connection_name
      "run.googleapis.com/cpu-throttling"        = var.cpu_always_allocated ? false : true
      # "run.googleapis.com/sessionAffinity"       = var.sessionAffinity
    }, var.startup_cpu_boost ? { "run.googleapis.com/startup-cpu-boost" = var.startup_cpu_boost } : {}
  )

  template_annotations = merge(
    var.template_annotations,
    local.template_annotations_built,
    var.vpc_access_connector != "" ? { "run.googleapis.com/vpc-access-connector" = local.vpc_access_connector } : {},
    var.vpc_access_connector != "" ? { "run.googleapis.com/vpc-access-egress" = var.vpc_access_egress } : {}
  )

  service_annotations_writable = {
    "run.googleapis.com/ingress" = var.ingress
  }

  service_annotations = merge(local.service_annotations_writable, var.service_annotations)
}

########################################
# Cloud Run service definition section #
########################################

resource "google_cloud_run_service" "default" {
  project                    = var.project
  location                   = var.region
  name                       = var.name
  autogenerate_revision_name = true

  metadata {
    labels      = var.service_labels
    annotations = local.service_annotations
  }

  template {
    spec {
      service_account_name  = local.service_account_name
      container_concurrency = var.container_concurrency
      timeout_seconds       = var.timeout_seconds > 3600 ? 3600 : var.timeout_seconds

      containers {
        image       = var.image
        working_dir = var.working_dir != "" ? var.working_dir : null
        command     = var.container_command
        args        = var.argument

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
            value_from {
              secret_key_ref {
                name = env.value.secret_key
                key  = try(env.value.secret_version, "latest")
              }
            }
          }
        }

        dynamic "volume_mounts" {
          for_each = var.secret_volume_mounts

          content {
            name       = volume_mounts.key
            mount_path = volume_mounts.value.secret_mount_path
          }
        }

        ports {
          name           = var.ports.name
          container_port = var.ports.port
        }

        resources {
          requests = var.resource_requests
          limits   = var.resource_limits
        }

        dynamic "startup_probe" {
          for_each = length(var.startup_probe) > 0 ? [true] : []

          content {
            initial_delay_seconds = try(var.startup_probe.initial_delay_seconds, 0)
            timeout_seconds       = try(var.startup_probe.timeout_seconds, 1)
            period_seconds        = try(var.startup_probe.period_seconds, 10)
            failure_threshold     = try(var.startup_probe.failure_threshold, 3)

            dynamic "http_get" {
              for_each = length(var.startup_probe.http_get) > 0 ? [true] : []

              content {
                path = try(var.startup_probe.http_get.path, "/")

                dynamic "http_headers" {
                  for_each = try(var.startup_probe.http_get.http_headers, [])

                  content {
                    name  = http_headers.value.name
                    value = http_headers.value.value
                  }
                }
              }
            }

            dynamic "tcp_socket" {
              for_each = length(var.startup_probe.http_get) > 0 ? [] : [true]

              content {
                port = try(var.startup_probe.tcp_socket.port, var.ports.port)
              }
            }
          }
        } // startup_probe

        dynamic "liveness_probe" {
          for_each = length(var.liveness_probe) > 0 ? [true] : []

          content {
            initial_delay_seconds = try(var.liveness_probe.initial_delay_seconds, 0)
            timeout_seconds       = try(var.liveness_probe.timeout_seconds, 1)
            period_seconds        = try(var.liveness_probe.period_seconds, 10)
            failure_threshold     = try(var.liveness_probe.failure_threshold, 3)

            dynamic "http_get" {
              for_each = length(var.liveness_probe.http_get) > 0 ? [true] : []

              content {
                path = try(var.liveness_probe.http_get.path, "/")

                dynamic "http_headers" {
                  for_each = try(var.liveness_probe.http_get.http_headers, [])

                  content {
                    name  = http_headers.value.name
                    value = http_headers.value.value
                  }
                }
              }
            }
          }
        } // liveness_probe
      }   // containers

      dynamic "volumes" {
        for_each = var.secret_volume_mounts

        content {
          name = volumes.key
          secret {
            secret_name = volumes.value.secret_key
            # default_mode = try(volumes.value.secret_mount_mode, "0644")
            items {
              key  = try(volumes.value.secret_version, "latest")
              path = volumes.value.secret_mount_name
            }
          }
        }
      }
    } //spec

    metadata {
      labels      = var.template_labels
      annotations = local.template_annotations
    }
  } // template  

  dynamic "traffic" {
    for_each = var.traffic

    content {
      revision_name   = try(traffic.value.revision_name, "") == "" ? null : traffic.value.revision_name
      percent         = try(traffic.value.percent, 100)
      latest_revision = try(traffic.value.latest_revision, true)
    }
  }

  lifecycle {
    ignore_changes = [
      metadata[0].annotations["run.googleapis.com/operation-id"],
      template[0].metadata[0].labels["run.googleapis.com/startupProbeType"]
    ]
  }
}
