locals {
}

resource "google_sql_database_instance" "default" {
  project = var.project
  region  = var.region

  name             = var.name
  database_version = var.database_version

  maintenance_version  = var.maintenance_version == "" ? null : var.maintenance_version
  master_instance_name = var.master_instance_name == "" ? null : var.master_instance_name

  # root_password       = var.root_password
  encryption_key_name = var.encryption_key_name

  deletion_protection = var.deletion_protection

  settings {
    tier                        = var.tier
    edition                     = var.edition
    user_labels                 = var.labels
    activation_policy           = var.activation_policy
    availability_type           = var.availability_type
    collation                   = var.collation
    connector_enforcement       = var.connector_enforcement
    deletion_protection_enabled = var.deletion_protection_enabled
    disk_autoresize             = var.disk_autoresize
    disk_autoresize_limit       = var.disk_autoresize_limit
    disk_size                   = var.disk_size > 9 ? var.disk_size : 10
    disk_type                   = var.disk_type
    pricing_plan                = var.pricing_plan
    time_zone                   = startswith(var.database_version, "SQLSERVER") ? var.time_zone : null

    dynamic "advanced_machine_features" {
      for_each = var.threads_per_core > 0 && startswith(var.database_version, "SQLSERVER") ? [true] : []

      content {
        threads_per_core = var.threads_per_core
      }
    }

    dynamic "database_flags" {
      for_each = var.database_flags

      content {
        name  = database_flags.value.name
        value = database_flags.value.value
      }
    }

    dynamic "active_directory_config" {
      for_each = var.ad_domain != "" && startswith(var.database_version, "SQLSERVER") ? [true] : []

      content {
        domain = var.ad_domain
      }
    }

    dynamic "data_cache_config" {
      for_each = var.data_cache_enabled && !startswith(var.database_version, "SQLSERVER") ? [true] : []

      content {
        data_cache_enabled = true
      }
    }

    dynamic "deny_maintenance_period" {
      for_each = length(var.deny_maintenance_period) > 0 ? [true] : []

      content {
        end_date   = var.deny_maintenance_period.end_date
        start_date = var.deny_maintenance_period.start_date
        time       = var.deny_maintenance_period.time
      }
    }

    dynamic "sql_server_audit_config" {
      for_each = startswith(var.database_version, "SQLSERVER") && length(var.sql_server_audit_config) > 0 ? [true] : []

      content {
        bucket             = try("gs://${var.sql_server_audit_config.bucket}", null)
        upload_interval    = try("${var.sql_server_audit_config.upload_interval}s", null)
        retention_interval = try("${var.sql_server_audit_config.retention_interval}s", null)
      }
    }

    dynamic "backup_configuration" {
      for_each = length(var.backup_configuration) > 0 || var.master_instance_name == var.name ? [true] : []

      content {
        binary_log_enabled             = var.master_instance_name == var.name && startswith(var.database_version, "MYSQL") ? true : try(var.backup_configuration.binary_log_enabled, null)
        enabled                        = try(var.backup_configuration.enabled, null)
        start_time                     = try(var.backup_configuration.start_time, null)
        point_in_time_recovery_enabled = !startswith(var.database_version, "MYSQL") && try(var.backup_configuration.point_in_time_recovery_enabled, false)
        location                       = try(var.backup_configuration.location, null)
        transaction_log_retention_days = try(var.backup_configuration.transaction_log_retention_days, null)

        dynamic "backup_retention_settings" {
          for_each = length(try(var.backup_configuration.backup_retention_settings, {})) > 0 ? [true] : []

          content {
            retained_backups = try(var.backup_configuration.backup_retention_settings.retained_backups, 7)
            retention_unit   = try(var.backup_configuration.backup_retention_settings.retention_unit, "COUNT")
          }
        }
      }
    }

    dynamic "ip_configuration" {
      for_each = (length(var.ip_configuration) + length(var.authorized_networks) + length(var.psc_config)) > 0 ? [true] : []

      content {
        ipv4_enabled       = try(var.psc_config.psc_enabled, false) ? false : try(var.ip_configuration.ipv4_enabled, null)
        private_network    = try(var.psc_config.psc_enabled, false) ? null : try(var.ip_configuration.private_network, null)
        ssl_mode           = startswith(var.database_version, "SQLSERVER") ? null : try(var.ip_configuration.ssl_mode, null)
        allocated_ip_range = try(var.ip_configuration.allocated_ip_range, null)
        enable_private_path_for_google_cloud_services = (startswith(var.database_version, "SQLSERVER")
          ? null
          : try(var.ip_configuration.enable_private_path_for_google_cloud_services, null)
        )

        dynamic "authorized_networks" {
          for_each = try(var.psc_config.psc_enabled, false) || !try(var.ip_configuration.ipv4_enabled, false) ? [] : try(var.authorized_networks, [])

          content {
            expiration_time = try(authorized_networks.value.expiration_time, null)
            name            = try(authorized_networks.value.name, null)
            value           = authorized_networks.value.value
          }
        }


        dynamic "psc_config" {
          for_each = length(try(var.psc_config, {})) > 0 ? [true] : []

          content {
            psc_enabled               = try(var.psc_config.psc_enabled, false)
            allowed_consumer_projects = try(var.psc_config.allowed_consumer_projects, [])
          }
        }
      }
    }

    dynamic "location_preference" {
      for_each = length(var.location_preference) > 0 ? [true] : []

      content {
        follow_gae_application = try(var.location_preference.follow_gae_application, null)
        zone                   = try(var.location_preference.zone, null)
        secondary_zone         = try(var.location_preference.secondary_zone, null)
      }
    }

    dynamic "maintenance_window" {
      for_each = length(var.maintenance_window) > 0 ? [true] : []

      content {
        day          = try(var.maintenance_window.day, null)
        hour         = try(var.maintenance_window.hour, null)
        update_track = try(var.maintenance_window.update_track, "stable")
      }
    }

    dynamic "insights_config" {
      for_each = length(var.insights_config) > 0 && !startswith(var.database_version, "SQLSERVER") ? [true] : []

      content {
        query_insights_enabled  = try(var.insights_config.query_insights_enabled, null)
        query_string_length     = try(var.insights_config.query_string_length, null)
        record_application_tags = try(var.insights_config.record_application_tags, null)
        record_client_address   = try(var.insights_config.record_client_address, null)
        query_plans_per_minute  = try(var.insights_config.query_plans_per_minute, null)
      }
    }

    dynamic "password_validation_policy" {
      for_each = length(var.password_validation_policy) > 0 ? [true] : []

      content {
        min_length                  = try(var.password_validation_policy.min_length, null)
        complexity                  = try(var.password_validation_policy.complexity, null)
        reuse_interval              = try(var.password_validation_policy.reuse_interval, null)
        disallow_username_substring = try(var.password_validation_policy.disallow_username_substring, null)
        password_change_interval    = try(var.password_validation_policy.password_change_interval, null)
        enable_password_policy      = try(var.password_validation_policy.enable_password_policy, null)
      }
    }
  }

  dynamic "replica_configuration" {
    for_each = var.master_instance_name != "" && length(var.replica_configuration) > 0 ? [true] : []

    content {
      ca_certificate            = try(var.replica_configuration.ca_certificate, null)
      client_certificate        = try(var.replica_configuration.client_certificate, null)
      client_key                = try(var.replica_configuration.client_key, null)
      connect_retry_interval    = try(var.replica_configuration.connect_retry_interval, null)
      dump_file_path            = try(var.replica_configuration.dump_file_path, null)
      failover_target           = try(var.replica_configuration.failover_target, null)
      master_heartbeat_period   = try(var.replica_configuration.master_heartbeat_period, null)
      password                  = try(var.replica_configuration.password, null)
      ssl_cipher                = try(var.replica_configuration.ssl_cipher, null)
      username                  = try(var.replica_configuration.username, null)
      verify_server_certificate = try(var.replica_configuration.verify_server_certificate, null)
    }
  }

  dynamic "clone" {
    for_each = length(var.clone) > 0 ? [true] : []

    content {
      source_instance_name = var.clone.source_instance_name
      point_in_time        = try(var.clone.point_in_time, null)
      preferred_zone       = startswith(var.database_version, "POSTGRES") ? try(var.clone.preferred_zone, null) : null
      database_names       = startswith(var.database_version, "SQLSERVER") ? try(var.clone.database_names, null) : null
      allocated_ip_range   = try(var.clone.allocated_ip_range, null)
    }
  }

  dynamic "restore_backup_context" {
    for_each = length(var.restore_backup_context) > 0 ? [true] : []

    content {
      backup_run_id = var.restore_backup_context.backup_run_id
      instance_id   = try(var.restore_backup_context.instance_id, null)
      project       = try(var.restore_backup_context.project, null)
    }
  }

  lifecycle {
    ignore_changes = [
      # settings[0].ip_configuration[0].psc_config,
      # settings[0].ip_configuration[0].ipv4_enabled,
      # settings[0].ip_configuration[0].private_network
    ]
  }
}
