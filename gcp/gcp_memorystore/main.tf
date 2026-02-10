locals {
  replica_count = (var.tier == "BASIC" 
                  ? 0 
                  : (var.read_replicas_mode == "READ_REPLICAS_DISABLED" 
                    ? 1
                    : ( var.replica_count < 1 
                      ? 2
                      : min(var.replica_count, 5)
                      )
                    )
                  )
  
  alternative_location_id = var.alternative_location_id == "" ? null : var.alternative_location_id
}


resource "google_redis_instance" "default" {
  project        = var.project
  region         = var.region

  name           = var.name
  memory_size_gb = var.memory_size

  alternative_location_id  = var.tier != "BASIC" ? local.alternative_location_id : null
  auth_enabled             = var.auth_enabled
  authorized_network       = var.authorized_network
  connect_mode             = var.connect_mode
  display_name             = var.display_name
  labels                   = var.labels
  redis_configs            = var.redis_configs
  location_id              = var.location_id

  dynamic "persistence_config" {
    for_each = length(var.persistence_config) !=0 || var.delete_snapshots ? [true] : []
    
    content {
      persistence_mode        = var.delete_snapshots ? "DISABLED" : "RBD"
      rdb_snapshot_period     = try(var.persistence_config.rdb_snapshot_period, null)
      rdb_snapshot_start_time = try(var.persistence_config.rdb_snapshot_start_time, null)
    }
  }

  dynamic "maintenance_policy" {
    for_each = length(var.maintenance_policy) !=0 ? [true] : []
    
    content {
      description = try(var.maintenance_policy.description , null)
      weekly_maintenance_window {
        day = try(var.maintenance_policy.weekly_maintenance_window.day , null)
        start_time {
          hours   =  try(var.maintenance_policy.weekly_maintenance_window.start_time.hours , null)
          minutes =  try(var.maintenance_policy.weekly_maintenance_window.start_time.minutes , null)
          seconds =  try(var.maintenance_policy.weekly_maintenance_window.start_time.seconds , null)
          nanos   =  try(var.maintenance_policy.weekly_maintenance_window.start_time.nanos , null)
        }
      }
    }
  }

  redis_version            = var.redis_version
  reserved_ip_range        = var.reserved_ip_range
  tier                     = var.tier
  transit_encryption_mode  = var.transit_encryption_mode
  replica_count            = local.replica_count
  read_replicas_mode       = var.read_replicas_mode
  secondary_ip_range       = var.read_replicas_mode == "READ_REPLICAS_ENABLED" ? var.secondary_ip_range : null
  customer_managed_key     = var.customer_managed_key

  lifecycle {
    ignore_changes = [
      tier
    ]
  }

  timeouts {
    update = "40m"
  }
}
