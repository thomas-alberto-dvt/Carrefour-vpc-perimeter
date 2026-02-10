locals {
  labels = merge(var.labels, { managedby = "dsi-c4" })

  lb_ip_address = (
    var.fwd_rule_ip_address == ""
    ? null
    : (
      length(regexall("^projects/${var.project}/regions/${var.region}/addresses/.{1,}$", var.fwd_rule_ip_address)) > 0
      ? var.fwd_rule_ip_address
      : "projects/${var.project}/regions/${var.region}/addresses/${var.fwd_rule_ip_address}"
    )
  )
}
######################################
#### Create Internal Private IP #####
######################################

module "lb_ip_address" {
  source = "../gcp_ip_address"

  count = var.create_address ? 1 : 0

  project = var.project

  name   = "${var.name}-lb-ip"
  region = var.region

  address_type = "INTERNAL"
  network      = var.fwd_rule_network
  subnetwork   = var.fwd_rule_subnetwork
}

######################################
##### Zonal/Hybrid NEG Backend #######
######################################

# Network endpoint groups (NEGs) are zonal resources that represent collections of IP address and port combinations for GCP resources 
# within a single subnet. Each IP address and port combination is called a network endpoint.
resource "google_compute_network_endpoint_group" "neg" {
  name                  = "${var.name}-neg"
  network               = var.neg_network
  subnetwork            = var.hybrid_neg ? null : var.neg_subnetwork
  default_port          = var.neg_port
  zone                  = var.neg_zone
  network_endpoint_type = var.hybrid_neg ? "NON_GCP_PRIVATE_IP_PORT" : null
}

resource "google_compute_network_endpoints" "default-endpoint" {
  count                  = var.hybrid_neg ? 1 : 0
  zone                   = google_compute_network_endpoint_group.neg.zone
  network_endpoint_group = google_compute_network_endpoint_group.neg.id

  dynamic "network_endpoints" {
    for_each = var.endpoints
    content {
      port       = network_endpoints.value.port
      ip_address = network_endpoints.value.ip
    }

  }
}

resource "google_compute_region_backend_service" "default" {
  region                = var.region
  name                  = "${var.name}-backend"
  health_checks         = [google_compute_region_health_check.health_check.id]
  protocol              = "TCP"
  load_balancing_scheme = "INTERNAL_MANAGED"
  timeout_sec           = try(var.timeout_sec, 30)

  backend {
    group           = google_compute_network_endpoint_group.neg.id
    balancing_mode  = "CONNECTION"
    max_utilization = try(var.max_utilization, 1.0)
    max_connections = try(var.max_connections, 1024)
    capacity_scaler = 1.0
  }
}

resource "google_compute_region_health_check" "health_check" {
  name   = "${var.name}-hc"
  region = var.region

  timeout_sec        = 5
  check_interval_sec = 5

  tcp_health_check {
    port = var.neg_port
  }
}

######################################
########## Forwarding Rule ###########
######################################

resource "google_compute_subnetwork" "proxy_only_subnet" {
  count = var.create_proxy_only_subnet ? 1 : 0

  project = var.project
  region  = var.region

  name          = var.proxy_only_subnet_name
  ip_cidr_range = var.proxy_only_subnet_cidr
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "ACTIVE"
  network       = var.neg_network
}

resource "google_compute_region_target_tcp_proxy" "default" {
  name            = "${var.name}-target-tcp-proxy"
  region          = var.region
  backend_service = google_compute_region_backend_service.default.id
}

resource "google_compute_forwarding_rule" "default" {
  region = var.region
  name   = "${var.name}-fwd-rule"
  labels = local.labels

  project               = var.project
  ip_protocol           = "TCP"
  load_balancing_scheme = "INTERNAL_MANAGED"
  port_range            = var.fwd_rule_port
  network               = var.fwd_rule_network
  subnetwork            = var.fwd_rule_subnetwork
  target                = google_compute_region_target_tcp_proxy.default.id
  ip_address            = var.create_address ? module.lb_ip_address[0].id : local.lb_ip_address
  allow_global_access   = try(var.global_acess, true)
  depends_on            = [google_compute_subnetwork.proxy_only_subnet]
}
