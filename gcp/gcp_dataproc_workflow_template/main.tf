locals {
  service_account_scopes = try(var.gce_cluster_config.service_account_scopes, [
    "https://www.googleapis.com/auth/bigquery",
    "https://www.googleapis.com/auth/bigtable.admin.table",
    "https://www.googleapis.com/auth/bigtable.data",
    "https://www.googleapis.com/auth/cloud.useraccounts.readonly",
    "https://www.googleapis.com/auth/devstorage.full_control",
    "https://www.googleapis.com/auth/devstorage.read_write",
    "https://www.googleapis.com/auth/logging.write",
    "https://www.googleapis.com/auth/monitoring.write"
  ])
}

resource "google_dataproc_workflow_template" "template" {
  project  = var.project
  name     = lower(var.name) # "template-example"
  location = var.region      # "us-central1"
  labels   = var.labels

  # dag_timeout = var.dag_timeout

  dynamic "parameters" {
    for_each = var.parameters

    content {
      name        = parameters.value.name
      description = parameters.value.description
      fields      = parameters.value.fields

      dynamic "validation" {
        for_each = length(try(parameters.value.validation, {})) > 0 ? [true] : []

        content {
          regex {
            regexes = try(parameters.value.validation.regexes, [])
          }
          values {
            values = try(parameters.value.validation.values, [])
          }
        }
      }
    }
  }

  dynamic "jobs" {
    for_each = var.jobs

    content {
      step_id               = lower(jobs.key)
      labels                = merge(try(jobs.value.labels, {}), { step = jobs.key })
      prerequisite_step_ids = try(flatten([jobs.value.prerequisite_step_ids]), null)

      dynamic "scheduling" {
        for_each = length(try(jobs.value.scheduling, {})) > 0 ? [true] : []

        content {
          max_failures_per_hour = try(jobs.value.scheduling.max_failures_per_hour, null)
          max_failures_total    = try(jobs.value.scheduling.max_failures_total, null)
        }
      }

      dynamic "hadoop_job" {
        for_each = jobs.value.job_type == "hadoop_job" ? [true] : []

        content {
          archive_uris  = try(flatten([jobs.value.archive_uris]), null)
          args          = try(flatten([jobs.value.args]), null)
          file_uris     = try(flatten([jobs.value.file_uris]), null)
          jar_file_uris = try(flatten([jobs.value.jar_file_uris]), null)

          main_class        = try(jobs.value.main_class, null)
          main_jar_file_uri = try(jobs.value.main_jar_file_uri, null)
          properties        = try(jobs.value.properties, null)

          dynamic "logging_config" {
            for_each = length(try(jobs.value.driver_log_levels, {})) > 0 ? [true] : []

            content {
              driver_log_levels = jobs.value.driver_log_levels
            }
          }
        }
      }

      dynamic "hive_job" {
        for_each = jobs.value.job_type == "hive_job" ? [true] : []

        content {
          continue_on_failure = try(jobs.value.continue_on_failure, false)
          jar_file_uris       = try(flatten([jobs.value.jar_file_uris]), null)
          properties          = try(jobs.value.properties, null)
          script_variables    = try(jobs.value.script_variables, null)
          query_file_uri      = try(jobs.value.query_file_uri, null)

          dynamic "query_list" {
            for_each = length(try(jobs.value.queries, [])) > 0 ? [true] : []

            content {
              queries = try(flatten([jobs.value.jar_file_uris]), null)
            }
          }
        }
      }

      dynamic "pig_job" {
        for_each = jobs.value.job_type == "pig_job" ? [true] : []

        content {
          continue_on_failure = try(jobs.value.continue_on_failure, false)
          jar_file_uris       = try(flatten([jobs.value.jar_file_uris]), null)
          properties          = try(jobs.value.properties, null)
          script_variables    = try(jobs.value.script_variables, null)
          query_file_uri      = try(jobs.value.query_file_uri, null)

          dynamic "query_list" {
            for_each = length(try(jobs.value.queries, [])) > 0 ? [true] : []

            content {
              queries = try(flatten([jobs.value.jar_file_uris]), null)
            }
          }

          dynamic "logging_config" {
            for_each = length(try(jobs.value.driver_log_levels, {})) > 0 ? [true] : []

            content {
              driver_log_levels = jobs.value.driver_log_levels
            }
          }
        }
      }

      dynamic "presto_job" {
        for_each = jobs.value.job_type == "presto_job" ? [true] : []

        content {
          continue_on_failure = try(jobs.value.continue_on_failure, false)
          client_tags         = try(flatten([jobs.value.client_tags]), null)
          output_format       = try(jobs.value.output_format, null)
          properties          = try(jobs.value.properties, null)
          query_file_uri      = try(jobs.value.query_file_uri, null)

          dynamic "query_list" {
            for_each = length(try(jobs.value.queries, [])) > 0 ? [true] : []

            content {
              queries = try(flatten([jobs.value.jar_file_uris]), null)
            }
          }

          dynamic "logging_config" {
            for_each = length(try(jobs.value.driver_log_levels, {})) > 0 ? [true] : []

            content {
              driver_log_levels = jobs.value.driver_log_levels
            }
          }
        }
      }

      dynamic "pyspark_job" {
        for_each = jobs.value.job_type == "pyspark_job" ? [true] : []

        content {
          archive_uris         = try(flatten([jobs.value.archive_uris]), null)
          args                 = try(flatten([jobs.value.args]), null)
          file_uris            = try(flatten([jobs.value.file_uris]), null)
          jar_file_uris        = try(flatten([jobs.value.jar_file_uris]), null)
          python_file_uris     = try(flatten([jobs.value.python_file_uris]), null)
          properties           = try(jobs.value.properties, null)
          main_python_file_uri = try(jobs.value.main_python_file_uri, null)

          dynamic "logging_config" {
            for_each = length(try(jobs.value.driver_log_levels, {})) > 0 ? [true] : []

            content {
              driver_log_levels = jobs.value.driver_log_levels
            }
          }
        }
      }

      dynamic "spark_job" {
        for_each = jobs.value.job_type == "spark_job" ? [true] : []

        content {
          archive_uris  = try(flatten([jobs.value.archive_uris]), null)
          args          = try(flatten([jobs.value.args]), null)
          file_uris     = try(flatten([jobs.value.file_uris]), null)
          jar_file_uris = try(flatten([jobs.value.jar_file_uris]), null)

          main_class        = try(jobs.value.main_class, null)
          main_jar_file_uri = try(jobs.value.main_jar_file_uri, null)
          properties        = try(jobs.value.properties, null)

          dynamic "logging_config" {
            for_each = length(try(jobs.value.driver_log_levels, {})) > 0 ? [true] : []

            content {
              driver_log_levels = jobs.value.driver_log_levels
            }
          }
        }
      }

      dynamic "spark_r_job" {
        for_each = jobs.value.job_type == "spark_r_job" ? [true] : []

        content {
          archive_uris = try(flatten([jobs.value.archive_uris]), null)
          args         = try(flatten([jobs.value.args]), null)
          file_uris    = try(flatten([jobs.value.file_uris]), null)

          main_r_file_uri = try(jobs.value.main_r_file_uri, null)
          properties      = try(jobs.value.properties, null)

          dynamic "logging_config" {
            for_each = length(try(jobs.value.driver_log_levels, {})) > 0 ? [true] : []

            content {
              driver_log_levels = jobs.value.driver_log_levels
            }
          }
        }
      }

      dynamic "spark_sql_job" {
        for_each = jobs.value.job_type == "spark_sql_job" ? [true] : []

        content {
          jar_file_uris = try(flatten([jobs.value.jar_file_uris]), null)

          properties       = try(jobs.value.properties, null)
          script_variables = try(jobs.value.script_variables, null)
          query_file_uri   = try(jobs.value.query_file_uri, null)

          dynamic "query_list" {
            for_each = length(try(jobs.value.queries, [])) > 0 ? [true] : []

            content {
              queries = try(flatten([jobs.value.jar_file_uris]), null)
            }
          }

          dynamic "logging_config" {
            for_each = length(try(jobs.value.driver_log_levels, {})) > 0 ? [true] : []

            content {
              driver_log_levels = jobs.value.driver_log_levels
            }
          }
        }
      }
    }
  }

  placement {
    dynamic "cluster_selector" {
      for_each = length(try(var.cluster_labels, {})) > 0 && !var.managed_cluster ? [true] : []

      content {
        cluster_labels = var.cluster_labels
      }
    }

    dynamic "managed_cluster" {
      for_each = var.managed_cluster ? [true] : []

      content {
        cluster_name = "${substr(var.name, 0, 25)}-dp-cluster"
        labels       = { cluster = "${substr(var.name, 0, 25)}-dp-cluster" }

        config {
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
                node_group = var.gce_cluster_config.node_group_uri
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
            image            = try(var.master_config.image_uri, null)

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
            image            = try(var.worker_config.image_uri, null)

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

          # secondary_worker_config {
          #   num_instances    = try(var.secondary_worker_config.num_instances, null)
          #   machine_type     = try(var.secondary_worker_config.machine_type, "n1-standard-4")
          #   min_cpu_platform = try(var.secondary_worker_config.min_cpu_platform, null)
          #   image            = try(var.secondary_worker_config.image_uri, null)
          # 
          #   disk_config {
          #     boot_disk_type    = try(var.secondary_worker_config.boot_disk_type, null)
          #     boot_disk_size_gb = try(var.secondary_worker_config.boot_disk_size_gb, null)
          #     num_local_ssds    = try(var.secondary_worker_config.num_local_ssds, 0)
          #   }
          # 
          #   dynamic "accelerators" {
          #     for_each = try(var.secondary_worker_config.accelerators, [])
          # 
          #     content {
          #       accelerator_type  = accelerators.value.accelerator_type
          #       accelerator_count = accelerators.value.accelerator_count
          #     }
          #   }
          # }

          dynamic "software_config" {
            for_each = length(var.software_config) > 0 ? [true] : []

            content {
              image_version       = try(var.software_config.image_version, null)
              properties          = try(var.software_config.override_properties, {})
              optional_components = try(var.software_config.optional_components, [])
            }
          }

          dynamic "security_config" {
            for_each = length(var.kerberos_config) > 0 ? [true] : []

            content {
              dynamic "kerberos_config" {
                for_each = length(var.kerberos_config) > 0 ? [true] : []

                content {
                  cross_realm_trust_admin_server    = try(var.kerberos_config.cross_realm_trust_admin_server, null)
                  cross_realm_trust_kdc             = try(var.kerberos_config.cross_realm_trust_kdc, null)
                  cross_realm_trust_realm           = try(var.kerberos_config.cross_realm_trust_realm, null)
                  cross_realm_trust_shared_password = try(var.kerberos_config.cross_realm_trust_shared_password_uri, null)
                  enable_kerberos                   = try(var.kerberos_config.enable_kerberos, null)
                  kdc_db_key                        = try(var.kerberos_config.kdc_db_key_uri, null)
                  key_password                      = try(var.kerberos_config.key_password_uri, null)
                  keystore                          = try(var.kerberos_config.keystore_uri, null)
                  keystore_password                 = try(var.kerberos_config.key_password_uri, null)
                  kms_key                           = try(var.kerberos_config.kms_key_uri, null)
                  realm                             = try(var.kerberos_config.realm, null)
                  root_principal_password           = try(var.kerberos_config.root_principal_password_uri, null)
                  tgt_lifetime_hours                = try(var.kerberos_config.tgt_lifetime_hours, null)
                  truststore_password               = try(var.kerberos_config.truststore_password_uri, null)
                  truststore                        = try(var.kerberos_config.truststore_uri, null)
                }
              }
            }
          }

          dynamic "autoscaling_config" {
            for_each = var.autoscaling_policy != "" ? [true] : []

            content {
              policy = (length(regexall("^projects/${var.project}/regions/${var.region}/autoscalingPolicies/.{1,}$", var.autoscaling_policy)) == 0
                ? "projects/${var.project}/regions/${var.region}/autoscalingPolicies/${var.autoscaling_policy}"
                : var.autoscaling_policy
              )
            }
          }

          dynamic "initialization_actions" {
            for_each = var.initialization_action

            content {
              executable_file   = try(initialization_actions.value.script, null)
              execution_timeout = try("${initialization_actions.value.timeout_sec}s", "300s")
            }
          }

          dynamic "encryption_config" {
            for_each = var.kms_key_name != "" ? [true] : []

            content {
              gce_pd_kms_key_name = var.kms_key_name
            }
          }

          dynamic "lifecycle_config" {
            for_each = length(var.lifecycle_config) > 0 ? [true] : []

            content {
              idle_delete_ttl  = try(var.lifecycle_config.idle_delete_ttl, null)
              auto_delete_ttl  = try(var.lifecycle_config.auto_delete_ttl, null)
              auto_delete_time = try(var.lifecycle_config.auto_delete_time, null)
            }
          }

          dynamic "endpoint_config" {
            for_each = var.enable_http_port_access ? [true] : []

            content {
              enable_http_port_access = var.enable_http_port_access
            }
          }
        }
      }
    }
  }
}
