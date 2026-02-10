locals {
  ip_address = (
    var.ip_address == ""
    ? null
    : (
      length(regexall("^projects/${var.project}/regions/${var.region}/addresses/.{1,}$", var.ip_address)) > 0
      ? var.ip_address
      : "projects/${var.project}/regions/${var.region}/addresses/${var.ip_address}"
    )
  )
}

## TBD:

# c4_private_service_connect should be able to creates forwarding_rules and global_forwarding_rules #
# At the moment it only supports fowarding_rules as a regional resource attached to an specific subnet #

module "psc_ip_address" {
  source = "../gcp_ip_address"

  count = var.create_address ? 1 : 0

  project = var.project

  name         = "${var.name}-psc-ip"
  address_type = "INTERNAL"
  network      = var.network
  subnetwork   = var.subnetwork
  purpose      = "GCE_ENDPOINT"
}

module "psc_endpoint" {
  source = "../gcp_forwarding_rule"

  project = var.project
  region  = var.region

  name          = var.name
  target        = var.target
  network       = var.network
  ip_address    = var.create_address ? module.psc_ip_address[0].id : local.ip_address
  global_access = try(var.global_access, true)
}
