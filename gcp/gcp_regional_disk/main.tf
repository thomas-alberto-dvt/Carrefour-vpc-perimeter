resource "google_compute_region_disk" "primary" {

  name                        = var.name                                                #Required
  replica_zones               = var.replica_zones                                       #Required
  description                 = var.description                                         #Optional
  labels                      = var.labels                                              #Optional
  size                        = var.size                                                #Optional
  physical_block_size_bytes   = var.physical_block_size_bytes                           #Optional
  type                        = var.type                                                #Optional
  source_disk                 = var.source_disk                                         #Optional
  licenses                    = var.licenses                                            #Optional
  region                      = var.region                                              #Optional
  snapshot                    = var.snapshot                                            #Optional
  project                     = var.project                                             #Optional

  dynamic "async_primary_disk"{                                                         #Optional
    for_each = length(var.async_primary_disk) !=0 ? [true] : []
    content {
        disk = try(var.async_primary_disk.disk)                                         #Required
    }
  }

  dynamic "guest_os_features"{                                                          #Optional
    for_each = length(var.guest_os_features) !=0 ? [true] : []
    content {
        type = try(var.guest_os_features.type)                                          #Required
    }
  }

  dynamic "disk_encryption_key"{                                                        #Optional
    for_each = length(var.disk_encryption_key) !=0 ? [true] : []
    content {
        raw_key = try(var.disk_encryption_key.raw_key)                                  #Optional
    }
  }

  dynamic "source_snapshot_encryption_key"{                                             #Optional
    for_each = length(var.source_snapshot_encryption_key) !=0 ? [true] : []
    content {
        raw_key = try(var.source_snapshot_encryption_key.raw_key)                       #Optional
    }
  }

}