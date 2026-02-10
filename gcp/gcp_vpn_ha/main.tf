locals {
  secret = random_id.secret.b64_url
}

resource "google_compute_ha_vpn_gateway" "ha_gateway" {
  count = var.create_vpn_gateway ? 1 : 0

  project = var.project
  region  = var.region

  name        = var.name
  network     = var.network
  description = var.description

  stack_type = var.stack_type
  dynamic "vpn_interfaces" {
    for_each = toset([for n in range(max(1, var.gateway_interfaces)) : "${n}"])
    content {
      id = vpn_interfaces.key
    }
  }
}

resource "google_compute_vpn_tunnel" "vpn_tunnel" {
  for_each = var.vpn_tunnels

  name                    = "${var.name}-tunnel-${each.key}"
  region                  = var.region
  project                 = var.project
  shared_secret           = each.value.shared_secret == "" ? local.secret : each.value.shared_secret
  ike_version             = var.ike_version
  local_traffic_selector  = var.local_traffic_selector
  remote_traffic_selector = var.remote_traffic_selector
  labels                  = var.labels

  vpn_gateway                     = try(var.create_vpn_gateway, false) == false ? null : google_compute_ha_vpn_gateway.ha_gateway[0].id
  vpn_gateway_interface           = each.value.vpn_gateway_interface
  peer_gcp_gateway                = each.value.peer_gcp_gateway
  peer_external_gateway_interface = try(each.value.peer_external_gateway_interface, 0)
  router                          = var.router
}

resource "google_compute_router_peer" "router_peer" {
  for_each = var.vpn_tunnels

  name                      = "${var.name}-peer-${each.key}"
  project                   = var.project
  router                    = var.router
  region                    = var.region
  peer_ip_address           = each.value.peer_bgp_ip
  peer_asn                  = each.value.peer_asn
  advertised_route_priority = try(each.value.advertised_route_priority, 0)
  interface                 = google_compute_router_interface.router_interface[each.key].name
  advertise_mode            = try(each.value.advertise_mode, "DEFAULT")
  advertised_groups         = try(each.value.advertised_groups, [""])

  dynamic "advertised_ip_ranges" {
    for_each = try(each.value.advertised_ip_ranges, {})
    content {
      range       = advertised_ip_ranges.value.range
      description = try(advertised_ip_ranges.value.description, "")
    }
  }

  dynamic "bfd" {
    for_each = try(each.value.bfd.session_initialization_mode, "DISABLED") != "DISABLED" ? [true] : []

    content {
      session_initialization_mode = each.value.bfd.session_initialization_mode
      min_transmit_interval       = try(each.value.bfd.min_transmit_interval, 1000)
      min_receive_interval        = try(each.value.bfd.min_receive_interval, 1000)
      multiplier                  = try(each.value.bfd.multiplier, 5)
    }
  }

  dynamic "md5_authentication_key" {
    for_each = length(try(each.value.md5_authentication_key.md5_authentication_name, {})) > 0 ? [true] : []
    content {
      name = each.value.md5_authentication_key.md5_authentication_name
      key  = each.value.md5_authentication_key.md5_authentication_key
    }
  }
}

resource "google_compute_router_interface" "router_interface" {
  for_each = var.vpn_tunnels

  name    = "${var.name}-interface-${each.key}"
  region  = var.region
  project = var.project

  router     = var.router
  ip_range   = each.value.bgp_session_range
  vpn_tunnel = google_compute_vpn_tunnel.vpn_tunnel[each.key].name
}

resource "random_id" "secret" {
  byte_length = 8
}
