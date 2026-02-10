locals {
  capacity_gb = (var.tier == "BASIC_SSD" 
                  ? max(var.file_shares.capacity_gb, 2560)
                  : var.file_shares.capacity_gb
  )
}


resource "google_filestore_instance" "default" {
  project  = var.project

  name     = var.name
  tier     = var.tier

  file_shares {
    name        = var.file_shares.name
    capacity_gb = local.capacity_gb
    source_backup = try(var.file_shares.source_backup,"")
    dynamic "nfs_export_options" {
      for_each = try(var.file_shares.nfs_export_options, [])
      content {
        ip_ranges   = try(nfs_export_options.value.ip_ranges , null)
        access_mode = try(nfs_export_options.value.access_mode , null)
        squash_mode = try(nfs_export_options.value.squash_mode , null)
        anon_uid    = (try(nfs_export_options.value.squash_mode, "") == "ROOT_SQUASH"
                        ? try(nfs_export_options.value.anon_uid, null)
                        : null)
        anon_gid    = (try(nfs_export_options.value.squash_mode, "") == "ROOT_SQUASH"
                        ? try(nfs_export_options.value.anon_gid, null)
                        : null)
      }
    }
  }

  networks {
    network           = var.networks.network
    modes             = var.networks.modes
    reserved_ip_range = try(var.networks.reserved_ip_range, null)
    connect_mode      = try(var.networks.connect_mode, null)
  }
  
  description                 = var.description
  protocol                    = var.protocol
  labels                      = var.labels
  kms_key_name                = var.kms_key_name
  deletion_protection_enabled = var.deletion_protection_enabled
  deletion_protection_reason  = var.deletion_protection_reason

  dynamic "performance_config" {
    for_each = length(try(var.performance_config, [])) > 0 ? [true] : []
    content {
      dynamic "iops_per_tb" {
        for_each = try(var.performance_config.max_iops_per_tb, "") != "" ? [true] : []
        content {
          max_iops_per_tb = var.performance_config.max_iops_per_tb
        }
      }
      dynamic "fixed_iops" {
        for_each = try(var.performance_config.max_iops, "") != "" ? [true] : []
        content {
          max_iops = var.performance_config.max_iops
        }
      }
    }
  }

  location     = var.location

  lifecycle {
    ignore_changes = [
      tier,
      file_shares[0].name,
      location
    ]
  }
}
