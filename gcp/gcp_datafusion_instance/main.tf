resource "google_data_fusion_instance" "default" {
  project = var.project
  region  = var.region
  zone    = var.type == "DEVELOPER" ? var.zone : null

  name = var.name
  type = var.type

  display_name = var.display_name
  description  = var.description
  labels       = var.labels

  enable_stackdriver_logging    = var.enable_stackdriver_logging
  enable_stackdriver_monitoring = var.enable_stackdriver_monitoring
  enable_rbac                   = var.enable_rbac

  options = var.options
  version = var.data_fusion_version

  dataproc_service_account = var.dataproc_service_account
  private_instance         = var.private_instance

  dynamic "accelerators" {
    for_each = var.accelerators

    content {
      accelerator_type = accelerators.value.accelerator_type
      state            = coalesce(try(accelerators.value.state, false), false)
    }
  }

  dynamic "crypto_key_config" {
    for_each = length(var.crypto_key_config) > 0 ? [true] : []

    content {
      key_reference = var.crypto_key_config.key_reference
    }
  }

  dynamic "event_publish_config" {
    for_each = length(var.event_publish_config) > 0 ? [true] : []

    content {
      enabled = var.event_publish_config.enabled
      topic   = var.event_publish_config.topic
    }
  }

  dynamic "network_config" {
    for_each = length(var.network_config) > 0 ? [true] : []

    content {
      network       = split("/", var.network_config.network)[length(split("/", var.network_config.network)) - 1]
      ip_allocation = var.network_config.ip_allocation
    }
  }

}
