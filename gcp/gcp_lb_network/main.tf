locals {
  load_balancing_scheme = var.facing == "EXTERNAL" ? "EXTERNAL_MANAGED" : (var.facing == "EXTERNAL_CLASSIC" ? "EXTERNAL" : "INTERNAL_MANAGED")

  name = var.name

  global       = var.facing == "EXTERNAL" && !var.regional ? true : false
  cross_region = var.facing == "INTERNAL" && !var.regional ? true : false

  self_ip_address    = var.ip_address_name != "" ? data.google_compute_address.lb_ip_address[0].address : var.ip_address
  created_ip_address = var.create_address ? module.lb_ip_address[0].address : null
  lb_ip_address      = local.self_ip_address != "" ? local.self_ip_address : local.created_ip_address

  network = (length(regexall("^projects/.{1,}/global/networks/.{1,}$", var.network)) > 0
    ? var.network
    : "projects/${var.project}/global/networks/${var.network}"
  )

  subnetwork = (length(regexall("^projects/.{1,}/regions/${var.region}/subnetworks/.{1,}$", var.subnetwork)) > 0
    ? var.subnetwork
    : "projects/${var.project}/regions/${var.region}/subnetworks/${var.subnetwork}"
  )

  target_proxy_type = (
    var.regional || local.cross_region && local.load_balancing_scheme == "INTERNAL_MANAGED" && var.ip_protocol == "TCP"
    ? "region_tcp"
    : (local.global && local.load_balancing_scheme == "INTERNAL_MANAGED" && var.ip_protocol == "TCP"
      ? "tcp"
      : "https"
    )
  )

  target_proxy_id = (
    local.target_proxy_type == "region_tcp"
    ? google_compute_region_target_tcp_proxy.default_region_tcp_proxy[0].id
    : (local.target_proxy_type == "tcp"
      ? google_compute_target_tcp_proxy.default_tcp_proxy[0].id
      : "https"
    )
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

##################################
##### Create Target Proxies ######
##################################
resource "google_compute_target_tcp_proxy" "default_tcp_proxy" {
  count = local.target_proxy_type == "tcp" ? 1 : 0

  project      = var.project
  name         = "${local.name}-tcp-proxy"
  description  = try(var.target_proxy_config.description, "")
  proxy_header = try(var.target_proxy_config.description, "NONE")
  proxy_bind   = local.load_balancing_scheme == "INTERNAL_SELF_MANAGED" ? try(var.target_proxy_config.description, false) : false

  backend_service = module.backend_service.id
}


resource "google_compute_region_target_tcp_proxy" "default_region_tcp_proxy" {
  count = local.target_proxy_type == "region_tcp" ? 1 : 0

  project      = var.project
  name         = "${local.name}-region-tcp-proxy"
  region       = var.region
  description  = try(var.target_proxy_config.description, "")
  proxy_header = try(var.target_proxy_config.description, "NONE")
  proxy_bind   = local.load_balancing_scheme == "INTERNAL_SELF_MANAGED" ? try(var.target_proxy_config.description, false) : false

  backend_service = module.backend_service.id
}

##################################
######## Forwarding Rule #########
##################################
#Global
resource "google_compute_global_forwarding_rule" "default" {
  count = local.global ? 1 : 0

  project = var.project
  name    = "${local.name}-fwd-rule"
  # network               = local.network
  # subnetwork            = local.subnetwork
  source_ip_ranges      = var.source_ip_ranges
  port_range            = length(var.port_range) > 0 ? var.port_range : null
  target                = local.target_proxy_id
  ip_address            = local.lb_ip_address
  ip_protocol           = var.ip_protocol
  ip_version            = var.ip_version
  load_balancing_scheme = local.load_balancing_scheme
  labels                = var.labels
  dynamic "service_directory_registrations" {
    for_each = var.service_directory_registrations != {} ? [true] : []
    content {
      namespace                = try(each.value.namespace, "")
      service_directory_region = try(each.value.service_directory_region, "")
    }
  }
}

# Non-global
resource "google_compute_forwarding_rule" "default" {
  count = local.global ? 0 : 1

  project               = var.project
  name                  = "${local.name}-fwd-rule"
  region                = var.region
  network               = local.network
  subnetwork            = local.subnetwork
  allow_global_access   = var.facing == "INTERNAL" ? var.allow_global_access : null
  load_balancing_scheme = local.load_balancing_scheme
  ip_address            = local.lb_ip_address
  ip_protocol           = var.ip_protocol
  ip_version            = null # not supported for regional fwd rules
  port_range            = var.port_range != "" ? var.port_range : null
  ports                 = var.all_ports == false && var.port_range == "" ? var.ports : null
  all_ports             = var.all_ports
  target                = local.target_proxy_id
  service_label         = var.service_label
  labels                = var.labels
}

##################################
######## Backend service #########
##################################

module "backend_service" {
  source = "../gcp_backend_service"

  project                         = var.project
  name                            = local.name
  region                          = local.cross_region ? try(var.backend_service.region, var.region) : var.region
  network                         = local.network
  subnetwork                      = local.subnetwork
  protocol                        = var.ip_protocol
  type                            = var.backend_service.type
  connection_draining_timeout_sec = var.backend_service.connection_draining_timeout_sec
  session_affinity                = var.backend_service.session_affinity
  load_balancing_scheme           = local.load_balancing_scheme
  locality_lb_policy              = var.backend_service.locality_lb_policy
  timeout_sec                     = var.backend_service.timeout_sec
  port                            = var.backend_service.port
  port_name                       = var.backend_service.port_name
  destination_port                = var.backend_service.destination_port

  backends     = try(var.backend_service.backends, {})
  health_check = merge(try(var.backend_service.health_check, {}), { type = "tcp" }) # Force health_check to TCP

  circuit_breakers = var.backend_service.circuit_breakers
  cdn_policy       = var.backend_service.cdn_policy
  failover_policy  = var.backend_service.failover_policy
  iap              = var.backend_service.iap
  log_config       = var.backend_service.log_config
}
