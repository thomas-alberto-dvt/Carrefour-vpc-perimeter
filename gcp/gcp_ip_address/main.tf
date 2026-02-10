locals {
  address       = var.address != "" ? var.address : null
  prefix_length = var.prefix_length > -1 ? var.prefix_length : null

  network = (
    var.network == ""
    ? null
    : (length(regexall("^projects/.{1,}/global/networks/.{1,}$", var.network)) > 0
      ? var.network
      : "projects/${var.project}/global/networks/${var.network}"
    )
  )

  subnetwork = (
    var.subnetwork == ""
    ? null
    : (length(regexall("^projects/.{1,}/regions/${var.region}/subnetworks/.{1,}$", var.subnetwork)) > 0
      ? var.subnetwork
      : "projects/${var.project}/regions/${var.region}/subnetworks/${var.subnetwork}"
    )
  )
}

resource "google_compute_address" "address" {
  count = var.global_ip ? 0 : 1

  # provider = google-beta

  project = var.project
  region  = var.region

  name        = var.name
  description = var.description
  labels      = var.labels

  prefix_length = var.prefix_length > -1 ? var.prefix_length : null
  address       = var.address_type == "INTERNAL" ? local.address : null
  address_type  = var.address_type
  purpose       = var.address_type == "EXTERNAL" ? null : coalesce(var.purpose, "GCE_ENDPOINT") # GCE_ENDPOINT, SHARED_LOADBALANCER_VIP, VPC_PEERING, IPSEC_INTERCONNECT, PRIVATE_SERVICE_CONNECT

  network_tier = var.address_type == "EXTERNAL" ? "PREMIUM" : null
  network      = var.address_type == "EXTERNAL" || !contains(["IPSEC_INTERCONNECT", "VPC_PEERING"], var.purpose) ? null : local.network
  subnetwork   = var.address_type == "INTERNAL" ? local.subnetwork : null
}

resource "google_compute_global_address" "global_address" {
  count = var.global_ip ? 1 : 0

  provider = google-beta

  project = var.project

  name        = var.name
  description = var.description
  labels      = var.labels

  ip_version    = var.ipv6 ? "IPV6" : "IPV4"
  prefix_length = var.purpose == "PRIVATE_SERVICE_CONNECT" && contains(["EXTERNAL", "INTERNAL"], var.address_type) ? null : local.prefix_length
  address       = var.address_type == "INTERNAL" ? local.address : null
  address_type  = var.address_type
  purpose       = var.address_type == "INTERNAL" && var.purpose != "" ? var.purpose : null # VPC_PEERING, PRIVATE_SERVICE_CONNECT

  network = var.address_type == "INTERNAL" ? local.network : null
}
