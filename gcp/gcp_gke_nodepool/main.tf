resource "google_container_node_pool" "general" {
  
  cluster                     = var.cluster #Required
  location                    = var.location  #Required
  
  dynamic autoscaling { #Optional
    for_each = length(var.autoscaling) !=0 ? [true] : []
    content {
      min_node_count            = var.autoscaling.min_node_count #Required
      max_node_count            = var.autoscaling.max_node_count #Required
      location_policy           = try(var.autoscaling.location_policy, null)
    }
  }

  initial_node_count            = var.initial_node_count #Optional

  lifecycle { 
    ignore_changes = [
      initial_node_count
    ]
  }  

  dynamic "management" { #Optional
    for_each = length(var.management) !=0 ? [true] : []
    content {
      auto_repair               = try(var.management.auto_repair, true) 
      auto_upgrade              = try(var.management.auto_upgrade, false)
    }
  }

  max_pods_per_node             = var.max_pods_per_node #Optional
  node_locations                = var.node_locations #Optional
  name                          = var.name #Required
  name_prefix                   = var.name_prefix #Optional

  dynamic "node_config" {
    for_each = length(var.node_config) !=0 ? [true] : []
    content {
      disk_size_gb              = try(var.node_config.disk_size_gb, null) #Optional
      disk_type                 = try(var.node_config.disk_type, null) #Optional
      image_type                = try(var.node_config.image_type, null) #Optional
      labels                    = try(var.node_config.labels, {}) #Optional
      local_ssd_count           = try(var.node_config.local_ssd_count, 0) #Optional
      machine_type              = try(var.node_config.machine_type, "e2-medium") #Optional
      oauth_scopes              = try(var.node_config.oauth_scopes, [
                                  "https://www.googleapis.com/auth/devstorage.read_only",
                                  "https://www.googleapis.com/auth/logging.write",
                                  "https://www.googleapis.com/auth/monitoring",
                                  "https://www.googleapis.com/auth/servicecontrol",
                                  "https://www.googleapis.com/auth/service.management.readonly",
                                  "https://www.googleapis.com/auth/trace.append",
                                ]) #Optional
      dynamic "kubelet_config" {
        for_each = try(var.node_config.kubelet_config != null ? [true] : [], [])
        content {
          cpu_manager_policy                     = try(var.node_config.kubelet_config.cpu_manager_policy, "") #Optional
          cpu_cfs_quota                          = try(var.node_config.kubelet_config.cpu_cfs_quota, null) #Optional
          cpu_cfs_quota_period                   = try(var.node_config.kubelet_config.cpu_cfs_quota_period, null) #Optional
          insecure_kubelet_readonly_port_enabled = try(var.node_config.kubelet_config.insecure_kubelet_readonly_port_enabled, null) #Optional
          pod_pids_limit                         = try(var.node_config.kubelet_config.pod_pids_limit, null) #Optional
        } 
      }
      preemptible               = try(var.node_config.preemptible, false) #Optional
      service_account           = try(var.node_config.service_account, "") #Optional
      dynamic "linux_node_config" {
        for_each = try(var.node_config.linux_node_config != null ? [true] : [], [])
        content {
          cgroup_mode           = try(var.node_config.cgroup_mode, "CGROUP_MODE_V1") #Optional
        } 
      }
      dynamic "shielded_instance_config" {
        for_each = try(var.node_config.shielded_instance_config != null ? [true] : [], [])
        content {
          enable_secure_boot    = try(var.node_config.enable_secure_boot, true) #Optional
        }
      }
    }

  }

  dynamic "network_config" { #Optional
    for_each = length(var.network_config) !=0 ? [true] : []
    content {
      enable_private_nodes      = try(var.network_config.enable_private_nodes, false) #Optional
      pod_ipv4_cidr_block       = try(var.network_config.pod_ipv4_cidr_block, "") #Optional
      pod_range                 = try(var.network_config.pod_range, "") #Optional

    }
    
  }

  node_count                  = var.node_count #Optional, can't be used with autosaling
  project                     = var.project #Optional
  
  dynamic "upgrade_settings" { #Optional
    for_each = length(var.upgrade_settings) !=0 ? [true] : []
    content {
      strategy                  = try(var.upgrade_settings.strategy, "SURGE") #Optional
      max_surge                 = try(var.upgrade_settings.max_surge, 0) #Optional
      max_unavailable           = try(var.upgrade_settings.max_unavailable, 0) #Optional
    }
  }


  version                     = var.node_version #Obligatory

  dynamic "placement_policy" { #Optional
    for_each = length(var.placement_policy) !=0 ? [true] : []
    content {
      type                      = var.placement_policy.type #Required
      policy_name               = try(var.placement_policy.policy_name, null) #Optional
      tpu_topology              = try(var.placement_policy.tpu_topology, null) #Optional
    }
  }
}
