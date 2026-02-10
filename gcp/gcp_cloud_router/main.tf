resource "google_compute_router" "cloud_router" {
  project = var.project

  region      = var.region
  name        = var.name
  network     = var.network
  description = try(var.description, "")

  encrypted_interconnect_router = try(var.encrypted_interconnect_router, false)

  bgp {
    asn               = var.bgp.asn
    advertise_mode    = try(var.bgp.advertise_mode, "CUSTOM")
    advertised_groups = try(var.bgp.advertised_groups, [""])

    dynamic "advertised_ip_ranges" {
      for_each = var.bgp.advertised_ip_ranges
      content {
        range       = advertised_ip_ranges.value.range
        description = try(advertised_ip_ranges.value.description, "")
      }
    }

    keepalive_interval = try(var.bgp.keepalive_interval, 20)
    #identifier_range   = try(var.bgp.identifier_range, "")
  }
}
