locals {
  network = (length(regexall("^https://www.googleapis.com/compute/v1/projects/${var.project}/global/networks/.{1,}$", var.network)) > 0
    ? var.network
    : (length(regexall("^projects/${var.project}/global/networks/.{1,}$", var.network)) > 0
      ? "https://www.googleapis.com/compute/v1/${var.network}"
      : "https://www.googleapis.com/compute/v1//projects/${var.project}/global/networks/${var.network}"
    )
  )

  peer_network = (length(regexall("^https://www.googleapis.com/compute/v1/projects/.{1,}/global/networks/.{1,}$", var.peer_network)) > 0
    ? var.peer_network
    : (length(regexall("^projects/.{1,}/global/networks/.{1,}$", var.peer_network)) > 0
      ? "https://www.googleapis.com/compute/v1/${var.peer_network}"
      : ""
    )
  )
}

resource "google_compute_network_peering" "default" {
  name         = var.name
  network      = local.network
  peer_network = local.peer_network

  import_custom_routes                = var.import_custom_routes
  import_subnet_routes_with_public_ip = var.import_subnet_routes_with_public_ip
  export_custom_routes                = var.export_custom_routes
  export_subnet_routes_with_public_ip = var.export_subnet_routes_with_public_ip
}
