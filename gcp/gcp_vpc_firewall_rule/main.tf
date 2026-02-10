locals {
  direction               = upper(var.direction)
  source_ranges           = local.direction == "INGRESS" && length(var.source_ranges) > 0 ? var.source_ranges : null
  source_tags             = length(var.source_tags) > 0 ? var.source_tags : null
  source_service_accounts = length(var.source_service_accounts) > 0 && length(concat(var.target_tags, var.source_tags)) == 0 ? var.source_service_accounts : null

  destination_ranges      = local.direction == "EGRESS" && length(var.destination_ranges) > 0 ? var.destination_ranges : null
  target_tags             = length(var.target_tags) > 0 ? var.target_tags : null
  target_service_accounts = length(var.target_service_accounts) > 0 ? var.target_service_accounts : null
}

resource "google_compute_firewall" "default" {
  project = var.project

  name        = var.name
  description = var.description

  network   = var.network
  priority  = var.priority
  direction = local.direction
  disabled  = var.disabled

  source_ranges           = local.source_ranges
  source_tags             = local.source_tags
  source_service_accounts = local.source_service_accounts

  destination_ranges      = local.destination_ranges
  target_tags             = local.target_tags
  target_service_accounts = local.target_service_accounts

  dynamic "allow" {
    for_each = var.allow

    content {
      protocol = allow.value.protocol
      ports    = try(allow.value.ports, null)
    }
  }

  dynamic "deny" {
    for_each = var.deny

    content {
      protocol = deny.value.protocol
      ports    = try(deny.value.ports, null)
    }
  }

  dynamic "log_config" {
    for_each = length(var.log_config) > 0 ? [true] : []

    content {
      metadata = try(var.log_config.metadata, "INCLUDE_ALL_METADATA")
    }
  }
}
