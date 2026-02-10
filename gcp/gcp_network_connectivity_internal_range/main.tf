locals {
  network = length(regexall("^projects/${var.project}/global/networks/.{1,}$", var.network)) > 0 ? var.network : "projects/${var.project}/locations/global/networks/${var.network}"
  # must be FQDN:  projects/my-project/global/networks/my-network
}

resource "google_network_connectivity_internal_range" "default" {
  name    = var.name
  project = var.project

  description = var.description
  network = local.network
  usage   = var.usage
  peering = var.peering
  ip_cidr_range = var.ip_cidr_range

  labels  = var.labels
}