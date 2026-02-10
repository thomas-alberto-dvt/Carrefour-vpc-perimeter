locals {
  service_account_scopes = concat(try(var.gce_cluster_config.service_account_scopes, [
    "https://www.googleapis.com/auth/bigquery",
    "https://www.googleapis.com/auth/bigtable.admin.table",
    "https://www.googleapis.com/auth/bigtable.data",
    "https://www.googleapis.com/auth/cloud.useraccounts.readonly",
    "https://www.googleapis.com/auth/devstorage.full_control",
    "https://www.googleapis.com/auth/devstorage.read_write",
    "https://www.googleapis.com/auth/logging.write",
    "https://www.googleapis.com/auth/monitoring.write"
    ]),
    [
      "https://www.googleapis.com/auth/cloud.useraccounts.readonly",
      "https://www.googleapis.com/auth/devstorage.read_write",
      "https://www.googleapis.com/auth/logging.write"
  ])
}

resource "google_dataproc_cluster" "default" {
  project = var.project

  name   = var.name
  region = var.region
  labels = var.labels

  graceful_decommission_timeout = var.graceful_decommission_timeout > -1 ? "${var.graceful_decommission_timeout}s" : null

  dynamic "cluster_config" {
    for_each = !var.gke_cluster ? [true] : []

    content {

      staging_bucket = var.staging_bucket
      temp_bucket    = var.temp_bucket

      gce_cluster_config {
        network                = var.subnetwork == "" ? var.network : null
        subnetwork             = var.subnetwork == "" ? null : var.subnetwork
        zone                   = try(var.gce_cluster_config.zone, null)
        service_account        = try(var.gce_cluster_config.service_account, null)
        service_account_scopes = local.service_account_scopes
        tags                   = try(var.gce_cluster_config.tags, [])
        internal_ip_only       = try(var.gce_cluster_config.internal_ip_only, true)
        metadata               = try(var.gce_cluster_config.metadata, {})


        dynamic "reservation_affinity" {
          for_each = length(try(var.gce_cluster_config.reservation_affinity, {})) > 0 ? [true] : []

          content {
            consume_reservation_type = try(var.gce_cluster_config.reservation_affinity.consume_reservation_type, null)
            key                      = try(var.gce_cluster_config.reservation_affinity.key, null)
            values                   = try(var.gce_cluster_config.reservation_affinity.values, null)
          }
        }

        dynamic "node_group_affinity" {
          for_each = try(var.gce_cluster_config.node_group_uri, "") != "" ? [true] : []

          content {
            node_group_uri = var.gce_cluster_config.node_group_uri
          }
        }

        dynamic "shielded_instance_config" {
          for_each = try(var.gce_cluster_config.shielded_instance_config, "") != "" ? [true] : []

          content {
            enable_secure_boot          = try(var.shielded_instance_config.enable_secure_boot, false)
            enable_vtpm                 = try(var.shielded_instance_config.enable_vtpm, false)
            enable_integrity_monitoring = try(var.shielded_instance_config.enable_integrity_monitoring, false)
          }
        }
      }

      master_config {
        num_instances    = try(var.master_config.num_instances, null)
        machine_type     = try(var.master_config.machine_type, "n1-standard-4")
        min_cpu_platform = try(var.master_config.min_cpu_platform, null)
        image_uri        = try(var.master_config.image_uri, null)

        disk_config {
          boot_disk_type    = try(var.master_config.boot_disk_type, null)
          boot_disk_size_gb = try(var.master_config.boot_disk_size_gb, null)
          num_local_ssds    = try(var.master_config.num_local_ssds, 0)
        }

        dynamic "accelerators" {
          for_each = try(var.master_config.accelerators, [])

          content {
            accelerator_type  = accelerators.value.accelerator_type
            accelerator_count = accelerators.value.accelerator_count
          }
        }
      }

      worker_config {
        num_instances    = try(var.worker_config.num_instances, null)
        machine_type     = try(var.worker_config.machine_type, "n1-standard-4")
        min_cpu_platform = try(var.worker_config.min_cpu_platform, null)
        image_uri        = try(var.worker_config.image_uri, null)

        disk_config {
          boot_disk_type    = try(var.worker_config.boot_disk_type, null)
          boot_disk_size_gb = try(var.worker_config.boot_disk_size_gb, null)
          num_local_ssds    = try(var.worker_config.num_local_ssds, 0)
        }

        dynamic "accelerators" {
          for_each = try(var.worker_config.accelerators, [])

          content {
            accelerator_type  = accelerators.value.accelerator_type
            accelerator_count = accelerators.value.accelerator_count
          }
        }
      }

      # preemptible_worker_config {
      dynamic "preemptible_worker_config" {
        for_each = length(var.preemptible_worker_config) > 0 ? [true] : []

        content {
          preemptibility = try(var.preemptible_worker_config.preemptibility, "PREEMPTIBLE")
          num_instances  = try(var.preemptible_worker_config.num_instances, 0)

          disk_config {
            boot_disk_type    = try(var.preemptible_worker_config.boot_disk_type, null)
            boot_disk_size_gb = try(var.preemptible_worker_config.boot_disk_size_gb, null)
            num_local_ssds    = try(var.preemptible_worker_config.num_local_ssds, 0)
          }
        }
      }

      dynamic "software_config" {
        for_each = length(var.software_config) > 0 ? [true] : []

        content {
          image_version       = try(var.software_config.image_version, null)
          override_properties = try(var.software_config.override_properties, {})
          optional_components = try(var.software_config.optional_components, [])
        }
      }

      dynamic "security_config" {
        for_each = length(var.kerberos_config) > 0 ? [true] : []

        content {
          dynamic "kerberos_config" {
            for_each = length(var.kerberos_config) > 0 ? [true] : []

            content {
              cross_realm_trust_admin_server        = try(var.kerberos_config.cross_realm_trust_admin_server, null)
              cross_realm_trust_kdc                 = try(var.kerberos_config.cross_realm_trust_kdc, null)
              cross_realm_trust_realm               = try(var.kerberos_config.cross_realm_trust_realm, null)
              cross_realm_trust_shared_password_uri = try(var.kerberos_config.cross_realm_trust_shared_password_uri, null)
              enable_kerberos                       = try(var.kerberos_config.enable_kerberos, null)
              kdc_db_key_uri                        = try(var.kerberos_config.kdc_db_key_uri, null)
              key_password_uri                      = try(var.kerberos_config.key_password_uri, null)
              keystore_uri                          = try(var.kerberos_config.keystore_uri, null)
              keystore_password_uri                 = try(var.kerberos_config.key_password_uri, null)
              kms_key_uri                           = try(var.kerberos_config.kms_key_uri, null)
              realm                                 = try(var.kerberos_config.realm, null)
              root_principal_password_uri           = try(var.kerberos_config.root_principal_password_uri, null)
              tgt_lifetime_hours                    = try(var.kerberos_config.tgt_lifetime_hours, null)
              truststore_password_uri               = try(var.kerberos_config.truststore_password_uri, null)
              truststore_uri                        = try(var.kerberos_config.truststore_uri, null)
            }
          }
        }
      }

      dynamic "autoscaling_config" {
        for_each = var.autoscaling_policy != "" ? [true] : []

        content {
          policy_uri = var.autoscaling_policy
        }
      }

      dynamic "initialization_action" {
        for_each = var.initialization_action

        content {
          script      = try(initialization_action.value.script, null)
          timeout_sec = try(initialization_action.value.timeout_sec, 300)
        }
      }

      dynamic "encryption_config" {
        for_each = var.kms_key_name != "" ? [true] : []

        content {
          kms_key_name = var.kms_key_name
        }
      }

      dynamic "lifecycle_config" {
        for_each = length(var.lifecycle_config) > 0 ? [true] : []

        content {
          idle_delete_ttl  = try(var.lifecycle_config.idle_delete_ttl, null)
          auto_delete_time = try(var.lifecycle_config.auto_delete_time, null)
        }
      }

      endpoint_config {
        enable_http_port_access = var.enable_http_port_access
      }

      dynamic "dataproc_metric_config" {
        for_each = length(var.dataproc_metric_config) > 0 ? [true] : []

        content {
          dynamic "metrics" {
            for_each = length(var.dataproc_metric_config) > 0 ? [true] : []

            content {
              metric_source    = try(var.dataproc_metric_config.metric_source, null)
              metric_overrides = try(var.dataproc_metric_config.metric_overrides, null)
            }
          }
        }
      }

      dynamic "metastore_config" {
        for_each = var.dataproc_metastore_service != "" ? [true] : []

        content {
          dataproc_metastore_service = var.dataproc_metastore_service
        }
      }
    }
  }

  dynamic "virtual_cluster_config" {
    for_each = var.gke_cluster ? [true] : []

    content {
      staging_bucket = var.staging_bucket

      dynamic "auxiliary_services_config" {
        for_each = "${var.dataproc_metastore_service}${var.dataproc_cluster}" != "" ? [true] : []

        content {
          dynamic "metastore_config" {
            for_each = var.dataproc_metastore_service != "" ? [true] : []
            content {
              dataproc_metastore_service = var.dataproc_metastore_service
            }
          }

          dynamic "spark_history_server_config" {
            for_each = var.dataproc_cluster != "" ? [true] : []

            content {
              dataproc_cluster = var.dataproc_cluster
            }
          }
        }
      }

      kubernetes_cluster_config {
        kubernetes_namespace = var.kubernetes_namespace

        kubernetes_software_config {
          component_version = var.kubernetes_software_config.component_version
          properties        = var.kubernetes_software_config.properties
        }

        gke_cluster_config {
          gke_cluster_target = var.gke_cluster_target

          dynamic "node_pool_target" {
            for_each = var.node_pool_target

            content {
              node_pool = node_pool_target.value.node_pool_target
              roles     = node_pool_target.value.node_pool_roles

              node_pool_config {
                autoscaling {
                  min_node_count = try(node_pool_target.value.min_node_count, 0)
                  max_node_count = max(try(node_pool_target.value.max_node_count, 1), try(node_pool_target.value.min_node_count, 0), 1)
                }

                config {
                  machine_type     = try(node_pool_target.value.machine_type, null)
                  local_ssd_count  = min(try(node_pool_target.value.local_ssd_count, 0), max(try(node_pool_target.value.max_node_count, 1), try(node_pool_target.value.min_node_count, 0), 1))
                  preemptible      = try(node_pool_target.value.preemptible, null)
                  min_cpu_platform = try(node_pool_target.value.min_cpu_platform, null)
                  spot             = try(node_pool_target.value.spot, null)
                }

                locations = node_pool_target.value.locations
              }
            }
          }
        }
      }
    }
  }
}
