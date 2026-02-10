locals {
  load_balancing_scheme = var.facing == "EXTERNAL" ? "EXTERNAL" : "INTERNAL"

  self_ip_address    = var.ip_address_name != "" ? data.google_compute_address.lb_ip_address[0].address : var.ip_address
  created_ip_address = var.create_address ? module.lb_ip_address[0].address : null
  lb_ip_address      = local.self_ip_address != "" ? local.self_ip_address : local.created_ip_address

  name = var.name

  network = (length(regexall("^projects/.{1,}/global/networks/.{1,}$", var.network)) > 0
    ? var.network
    : "projects/${var.project}/global/networks/${var.network}"
  )

  subnetwork = (length(regexall("^projects/.{1,}/regions/${var.region}/subnetworks/.{1,}$", var.subnetwork)) > 0
    ? var.subnetwork
    : "projects/${var.project}/regions/${var.region}/subnetworks/${var.subnetwork}"
  )
}


##################################
###### IP address section ########
##################################

data "google_compute_address" "lb_ip_address" {
  count = var.ip_address_name != "" ? 1 : 0

  project = var.project
  region  = var.region
  name    = var.ip_address_name
}

module "lb_ip_address" {
  source = "../gcp_ip_address"

  count = var.create_address ? 1 : 0

  project = var.project

  name   = "${var.name}-lb-ip"
  region = var.region

  address_type = "INTERNAL"
  network      = local.network
  subnetwork   = local.subnetwork
}

resource "google_compute_forwarding_rule" "default" {
  project                = var.project
  name                   = "${local.name}-fwd-rule"
  region                 = var.region
  network                = var.facing == "INTERNAL" ? local.network : null
  subnetwork             = var.facing == "INTERNAL" ? local.subnetwork : null
  allow_global_access    = var.facing == "INTERNAL" ? var.allow_global_access : null
  load_balancing_scheme  = local.load_balancing_scheme
  is_mirroring_collector = var.is_mirroring_collector
  backend_service        = var.facing == "INTERNAL" ? module.backend_service.id : null
  ip_address             = local.lb_ip_address
  ip_protocol            = var.ip_protocol
  ports                  = var.all_ports ? null : var.ports
  port_range             = var.ports == [""] || var.all_ports ? null : var.port_range
  all_ports              = var.ports == [""] ? null : var.all_ports
  service_label          = var.service_label
  labels                 = var.labels

  depends_on = [
    module.lb_ip_address
  ]
}

module "backend_service" {
  source = "../gcp_backend_service"

  project                         = var.project
  name                            = local.name
  region                          = var.region
  network                         = local.network
  protocol                        = var.ip_protocol
  type                            = var.backend_service.type
  connection_draining_timeout_sec = var.backend_service.connection_draining_timeout_sec
  session_affinity                = var.backend_service.session_affinity
  load_balancing_scheme           = local.load_balancing_scheme
  locality_lb_policy              = var.backend_service.locality_lb_policy
  timeout_sec                     = var.backend_service.timeout_sec
  port                            = var.backend_service.port
  destination_port                = var.backend_service.destination_port

  backends = var.backend_service.backends

  health_check = merge(var.backend_service.health_check, { type = "tcp" })

  cdn_policy      = var.backend_service.cdn_policy
  failover_policy = var.backend_service.fail_over_policy
  iap             = var.backend_service.iap
  log_config      = var.backend_service.log_config
}
