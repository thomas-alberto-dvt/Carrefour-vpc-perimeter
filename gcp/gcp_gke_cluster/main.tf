resource "google_container_cluster" "cluster_gke" {
  name                = var.name
  location            = var.location
  node_locations      = var.node_locations
  deletion_protection = var.deletion_protection

  dynamic "addons_config" {
    for_each = length(var.addons_config) != 0 ? [true] : []
    content {
      dynamic "http_load_balancing" {
        for_each = contains(keys(var.addons_config), "http_load_balancing") ? [true] : []
        content {
          disabled = var.addons_config.http_load_balancing
        }
      }
      dynamic "horizontal_pod_autoscaling" {
        for_each = contains(keys(var.addons_config), "horizontal_pod_autoscaling") ? [true] : []
        content {
          disabled = var.addons_config.horizontal_pod_autoscaling
        }
      }
      dynamic "network_policy_config" {
        for_each = contains(keys(var.addons_config), "network_policy_config") ? [true] : []
        content {
          disabled = var.addons_config.network_policy_config
        }
      }
      dynamic "gcp_filestore_csi_driver_config" {
        for_each = contains(keys(var.addons_config), "gcp_filestore_csi_driver_config") ? [true] : []
        content {
          enabled = var.addons_config.gcp_filestore_csi_driver_config
        }
      }
      dynamic "gcs_fuse_csi_driver_config" {
        for_each = contains(keys(var.addons_config), "gcs_fuse_csi_driver_config") ? [true] : []
        content {
          enabled = var.addons_config.gcs_fuse_csi_driver_config
        }
      }
      dynamic "cloudrun_config" {
        for_each = length(try(var.addons_config.cloudrun_config, [])) != 0 ? [true] : []
        content {
          disabled           = try(var.addons_config.cloudrun_config.disabled, null)
          load_balancer_type = try(var.addons_config.cloudrun_config.load_balancer_type, null)
        }
      }
      dynamic "dns_cache_config" {
        for_each = contains(keys(var.addons_config), "dns_cache_config") ? [true] : []
        content {
          enabled = var.addons_config.dns_cache_config
        }
      }
      dynamic "gce_persistent_disk_csi_driver_config" {
        for_each = contains(keys(var.addons_config), "gce_persistent_disk_csi_driver_config") ? [true] : []
        content {
          enabled = var.addons_config.gce_persistent_disk_csi_driver_config
        }
      }
      dynamic "gke_backup_agent_config" {
        for_each = contains(keys(var.addons_config), "gke_backup_agent_config") ? [true] : []
        content {
          enabled = var.addons_config.gke_backup_agent_config
        }
      }
      dynamic "config_connector_config" {
        for_each = contains(keys(var.addons_config), "config_connector_config") ? [true] : []
        content {
          enabled = var.addons_config.config_connector_config
        }
      }
    }
  }

  identity_service_config {
    enabled = var.identity_service_config
  }

  cluster_ipv4_cidr = length(var.ip_allocation_policy) != 0 ? null : var.cluster_ipv4_cidr



  dynamic "cluster_autoscaling" {
    for_each = length(var.cluster_autoscaling) != 0 ? [true] : []
    content {
      enabled             = var.cluster_autoscaling.enable_cluster_autoscaling
      autoscaling_profile = try(var.cluster_autoscaling.autoscaling_profile, null)
    }
  }

  dynamic "binary_authorization" {
    for_each = length(var.binary_authorization) != 0 ? [true] : []
    content {
      evaluation_mode = var.binary_authorization.evaluation_mode
    }
  }

  service_external_ips_config {
    enabled = var.service_external_ips_config
  }

  # dynamic "mesh_certificates" {
  #   for_each = length(var.binary_authorization) !=0 ? [true] : []
  #   content {
  #     enable_certificates = var.mesh_certificates.enable_certificates
  #   }
  # }
  # workload_identity_config {
  #   workload_pool = var.workload_pool
  # }

  dynamic "database_encryption" {
    for_each = length(var.database_encryption) != 0 ? [true] : []
    content {
      state    = try(var.database_encryption.state, null)
      key_name = try(var.database_encryption.key_name, null)
    }
  }

  description               = var.description
  default_max_pods_per_node = var.default_max_pods_per_node
  enable_shielded_nodes     = var.enable_shielded_nodes
  initial_node_count        = var.initial_node_count

  dynamic "ip_allocation_policy" {
    for_each = length(var.ip_allocation_policy) != 0 ? [true] : []
    content {
      cluster_secondary_range_name  = try(var.ip_allocation_policy.cluster_secondary_range_name, null)
      services_secondary_range_name = try(var.ip_allocation_policy.services_secondary_range_name, null)
      cluster_ipv4_cidr_block       = try(var.ip_allocation_policy.cluster_ipv4_cidr_block, null)
      services_ipv4_cidr_block      = try(var.ip_allocation_policy.services_ipv4_cidr_block, null)
      stack_type                    = try(var.ip_allocation_policy.stack_type, null)
      dynamic "additional_pod_ranges_config" {
        for_each = contains(keys(var.ip_allocation_policy), "additional_pod_ranges_config") ? [true] : []
        content {
          pod_range_names = try(var.ip_allocation_policy.additional_pod_ranges_config, null)
        }
      }
    }
  }

  networking_mode = var.networking_mode

  dynamic "logging_config" {
    for_each = length(var.logging_config) != 0 ? [true] : []
    content {
      enable_components = try(var.logging_config.enable_components, null)
    }
  }

  logging_service = var.logging_service

  dynamic "maintenance_policy" {
    for_each = length(var.maintenance_policy) != 0 ? [true] : []
    content {
      dynamic "daily_maintenance_window" {
        for_each = length(try(var.maintenance_policy.daily_maintenance_window, {})) != 0 ? [true] : []
        content {
          start_time = var.maintenance_policy.daily_maintenance_window.start_time
        }
      }
      dynamic "recurring_window" {
        for_each = length(try(var.maintenance_policy.recurring_window, {})) != 0 ? [true] : []
        content {
          start_time = var.maintenance_policy.recurring_window.start_time
          end_time   = var.maintenance_policy.recurring_window.end_time
          recurrence = var.maintenance_policy.recurring_window.recurrence
        }
      }
      dynamic "maintenance_exclusion" {
        for_each = try(var.maintenance_policy.maintenance_exclusion, [])
        content {
          exclusion_name = maintenance_exclusion.value.exclusion_name
          start_time     = maintenance_exclusion.value.start_time
          end_time       = maintenance_exclusion.value.end_time
          dynamic "exclusion_options" {
            for_each = maintenance_exclusion.value.exclusion_options != null ? [maintenance_exclusion.value.exclusion_options] : []
            content {
              scope = exclusion_options.value.scope
            }
          }
        }
      }
    }
  }

  dynamic "master_authorized_networks_config" {
    for_each = length(var.master_authorized_networks_config) != 0 ? [true] : []
    content {
      dynamic "cidr_blocks" {
        for_each = try(var.master_authorized_networks_config.cidr_blocks, [])
        content {
          cidr_block   = cidr_blocks.value.cidr_block
          display_name = cidr_blocks.value.display_name
        }
      }
      gcp_public_cidrs_access_enabled = try(var.master_authorized_networks_config.gcp_public_cidrs_access_enabled, false)
    }
  }

  min_master_version = var.min_master_version

  dynamic "monitoring_config" {
    for_each = length(var.monitoring_config) != 0 ? [true] : []
    content {
      enable_components = try(var.monitoring_config.enable_components, null)
      dynamic "managed_prometheus" {
        for_each = try(var.monitoring_config.managed_prometheus != null ? [true] : [], [])
        content {
          enabled = try(var.monitoring_config.managed_prometheus.enabled, null)
        }
      }
      dynamic "advanced_datapath_observability_config" {
        for_each = try(var.monitoring_config.advanced_datapath_observability_config != null ? [true] : [], [])
        content {
          enable_metrics = try(var.monitoring_config.advanced_datapath_observability_config.enable_metrics, null)
          enable_relay   = (try(var.monitoring_config.advanced_datapath_observability_config.enable_relay, false) || try(var.monitoring_config.advanced_datapath_observability_config.relay_mode, "DISABLED") != "DISABLED")
        }
      }
    }
  }

  monitoring_service = var.monitoring_service
  network            = var.network

  dynamic "network_policy" {
    for_each = length(var.network_policy) != 0 ? [true] : []
    content {
      provider = try(var.network_policy.provider, "PROVIDER_UNSPECIFIED")
      enabled  = try(var.network_policy.enabled, false)
    }
  }

  dynamic "notification_config" {
    for_each = length(var.notification_config) != 0 ? [true] : []
    content {
      dynamic "pubsub" {
        for_each = try(var.notification_config.pubsub != null ? [true] : [], [])
        content {
          enabled = try(var.notification_config.pubsub.enabled, null)
          topic   = try(var.notification_config.pubsub.topic, null)
          dynamic "filter" {
            for_each = try(var.notification_config.pubsub.filter != null ? [true] : [], [])
            content {
              event_type = try(var.notification_config.pubsub.filter.event_type, null)
            }
          }
        }
      }
    }
  }

  confidential_nodes {
    enabled = var.confidential_nodes
  }

  dynamic "authenticator_groups_config" {
    for_each = length(var.authenticator_groups_config) != 0 ? [true] : []
    content {
      security_group = try(var.authenticator_groups_config.security_group, null)
    }
  }

  dynamic "private_cluster_config" {
    for_each = length(var.private_cluster_config) != 0 ? [true] : []
    content {
      enable_private_nodes    = try(var.private_cluster_config.enable_private_nodes, false)
      enable_private_endpoint = try(var.private_cluster_config.enable_private_endpoint, false)
      master_ipv4_cidr_block = (try(var.private_cluster_config.enable_private_nodes, false)
        ? var.private_cluster_config.master_ipv4_cidr_block
      : try(var.private_cluster_config.master_ipv4_cidr_block, null))
      dynamic "master_global_access_config" {
        for_each = contains(keys(var.private_cluster_config), "master_global_access_config") ? [true] : []
        content {
          enabled = var.private_cluster_config.master_global_access_config.enabled
        }
      }
    }
  }
  dynamic "release_channel" {
    for_each = length(var.release_channel) != 0 ? [true] : []
    content {
      channel = try(var.release_channel.channel, "UNSPECIFIED")
    }
  }

  remove_default_node_pool = var.remove_default_node_pool
  resource_labels          = var.resource_labels

  dynamic "cost_management_config" {
    for_each = length(var.cost_management_config) != 0 ? [true] : []
    content {
      enabled = try(var.cost_management_config.enabled, null)
    }
  }

  subnetwork = var.subnetwork

  dynamic "vertical_pod_autoscaling" {
    for_each = length(var.vertical_pod_autoscaling) != 0 ? [true] : []
    content {
      enabled = try(var.vertical_pod_autoscaling.enabled, false)
    }
  }

  dynamic "workload_identity_config" {
    for_each = length(var.workload_identity_config) != 0 ? [true] : []
    content {
      workload_pool = try(var.workload_identity_config.workload_pool, null)
    }
  }

  enable_intranode_visibility = var.enable_intranode_visibility
  datapath_provider           = var.datapath_provider

  dynamic "dns_config" {
    for_each = length(var.dns_config) != 0 ? [true] : []
    content {
      cluster_dns        = try(var.dns_config.cluster_dns, null)
      cluster_dns_scope  = try(var.dns_config.cluster_dns_scope, null)
      cluster_dns_domain = try(var.dns_config.cluster_dns_domain, null)
    }
  }
}


