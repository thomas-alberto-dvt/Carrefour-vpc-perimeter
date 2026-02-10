# locals {
  # reserved_internal_range = length(regexall("^projects/${var.project}/global/internalRanges/.{1,}$", var.reserved_internal_range)) > 0 ? join("networkconnectivity.googleapis.com/", "${var.reserved_internal_range}") : "networkconnectivity.googleapis.com/projects/${var.project}/locations/global/internalRanges/${var.reserved_internal_range}"
# }

resource "google_compute_subnetwork" "vpc_subnetwork" {
  project = var.project

  ip_cidr_range = var.ip_cidr_range
  name          = var.name
  network       = var.network

  region      = var.region
  description = var.description
  purpose     = var.purpose
  role        = var.purpose == "REGIONAL_MANAGED_PROXY" ? var.role : null
  #reserved_internal_range = local.reserved_internal_range

  dynamic "secondary_ip_range" {
    for_each = var.secondary_ip_range != null ? var.secondary_ip_range : null

    content {
      range_name    = secondary_ip_range.value.range_name
      ip_cidr_range = secondary_ip_range.value.ip_cidr_range
    }
  }

  private_ip_google_access   = var.private_ip_google_access
  private_ipv6_google_access = var.private_ipv6_google_access == "" ? null : var.private_ipv6_google_access
  
  dynamic "log_config" {
    for_each = length(var.log_config) == 0 ? [] : [true]

    content {
      aggregation_interval = try(var.log_config.aggregation_interval, "INTERVAL_1_MIN") # Default aggregation
      flow_sampling        = try(var.log_config.flow_sampling, 0.2) # Default sample rate
      metadata             = try(var.log_config.metadata, null)
      metadata_fields      = try(var.log_config.metadata, "") == "CUSTOM_METADATA" ? try(var.log_config.metadata_fields, []) : null
      filter_expr          = try(var.log_config.filter_expr, null)
    }
  }

  stack_type       = var.stack_type
  ipv6_access_type = var.ipv6_access_type == "" ? null : var.ipv6_access_type
  send_secondary_ip_range_if_empty = var.send_secondary_ip_range_if_empty

  lifecycle {
    ignore_changes = [
      purpose,
      description
    ]
  }
}
