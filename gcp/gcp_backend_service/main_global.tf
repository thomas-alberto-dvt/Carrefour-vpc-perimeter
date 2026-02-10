locals {
  name         = var.name != "" ? var.name : "c4"
  backend_name = "${substr(local.name, 0, 63 - length("-${local.backend_tag[var.type]}-backend"))}-${local.backend_tag[var.type]}-backend"

  regional = var.region != ""

  network = (length(regexall("^projects/.{1,}/global/networks/.{1,}$", var.network)) > 0
    ? var.network
    : "projects/${var.project}/global/networks/${var.network}"
  )

  subnetwork = (length(regexall("^projects/.{1,}/regions/.{1,}/subnetworks/.{1,}$", var.subnetwork)) > 0
    ? var.subnetwork
    : "projects/${var.project}/regions/${var.region}/subnetworks/${var.subnetwork}"
  )

  balancing_mode = (contains(["PRIVATE_SERVICE_CONNECT", "SERVERLESS", "INTERNET"], var.type)
    ? "UTILIZATION"
    : (!contains(["HTTP", "HTTPS"], var.protocol)
      ? "CONNECTION"
      : ""
    )
  )

  locality_lb_policy = ((var.load_balancing_scheme == "INTERNAL_MANAGED" && contains(["HTTP", "HTTPS", "HTTP2"], var.protocol))
    ? (var.session_affinity == "GENERATED_COOKIE"
      ? "RING_HASH"
      : var.locality_lb_policy
    )
    : (var.load_balancing_scheme == "EXTERNAL" && !contains(["HTTP", "HTTPS", "HTTP2"], var.protocol) && contains(["MAGLEV", "WEIGHTED_MAGLEV"], var.locality_lb_policy)
      ? var.locality_lb_policy
      : null
    )
  )

  security_policy_id = (length(regexall("^projects/${var.project}/global/securityPolicies/.{1,}$", var.security_policy)) > 0
    ? var.security_policy
    : "projects/${var.project}/global/securityPolicies/${var.security_policy}"
  )
  security_policy = var.security_policy != "" ? local.security_policy_id : ""

  backend_tag = {
    GCE                     = "gce"
    INTERNET                = "internet"
    SERVERLESS              = "serverless"
    INSTANCE_GROUP          = "ig"
    PRIVATE_SERVICE_CONNECT = "psc"
    ZONAL_IP_PORT           = "zneg-ip-port"
    NON_GCP_PRIVATE_IP_PORT = "hybrid"
  }
}

##########################################
##### Global Network Endpoint Groups #####
##########################################

### Zonal NEG ###
resource "google_compute_network_endpoint_group" "zonal_neg" {
  for_each = { for k, v in var.backends : k => v if contains(["ZONAL_IP_PORT", "NON_GCP_PRIVATE_IP_PORT"], var.type) }

  project               = var.project
  name                  = "${replace(each.key, "_", "-")}-zneg-ip-port"
  description           = "${local.name} zonal endpoint group"
  default_port          = 443
  network_endpoint_type = var.type == "NON_GCP_PRIVATE_IP_PORT" ? "NON_GCP_PRIVATE_IP_PORT" : "GCE_VM_IP_PORT"
  network               = local.network
  subnetwork            = local.subnetwork != "" && var.type != "NON_GCP_PRIVATE_IP_PORT" ? local.subnetwork : null
  zone                  = each.value.zone != "" ? each.value.zone : null
}

resource "google_compute_network_endpoints" "zonal_nes" {
  for_each = { for k, v in var.backends : k => v if contains(["ZONAL_IP_PORT", "NON_GCP_PRIVATE_IP_PORT"], var.type) }

  project                = var.project
  zone                   = each.value.zone != "" ? each.value.zone : null
  network_endpoint_group = google_compute_network_endpoint_group.zonal_neg[each.key].id

  dynamic "network_endpoints" {
    for_each = each.value.network_endpoints
    content {
      instance   = network_endpoints.value.instance
      ip_address = network_endpoints.value.ip_address
      port       = network_endpoints.value.port
    }
  }
  depends_on = [
    google_compute_network_endpoint_group.zonal_neg
  ]
}

### Internet Network Endpoint Groups ###
resource "google_compute_global_network_endpoint_group" "internet_neg" {
  for_each = { for k, v in var.backends : k => v if !local.regional && var.type == "INTERNET" }

  project               = var.project
  name                  = "${replace(each.key, "_", "-")}-internet-neg"
  description           = "${local.name} internet network endpoint group"
  network_endpoint_type = length(regexall("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", each.value.domain)) > 0 ? "INTERNET_IP_PORT" : "INTERNET_FQDN_PORT"
  default_port          = 443
}

resource "google_compute_global_network_endpoint" "internet_ne" {
  for_each = { for k, v in var.backends : k => v if !local.regional && var.type == "INTERNET" }

  project                       = var.project
  global_network_endpoint_group = google_compute_global_network_endpoint_group.internet_neg[each.key].id
  fqdn                          = length(regexall("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", each.value.domain)) < 1 ? each.value.domain : null
  ip_address                    = length(regexall("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", each.value.domain)) > 0 ? each.value.domain : null
  port                          = each.value.external_endpoint_port

  depends_on = [
    google_compute_global_network_endpoint_group.internet_neg
  ]
}

### Serverless Network Endpoint Groups ### -> Declared at main_regional.tf

### PSC Network Endpoint Groups ### -> Declared at main_regional.tf

##################################
####### Health-checks ############
##################################

# Create Health Checks for endpoints
resource "google_compute_health_check" "default" {
  count = !local.regional && !contains(["SERVERLESS", "PRIVATE_SERVICE_CONNECT", "INTERNET"], var.type) ? 1 : 0

  project            = var.project
  name               = "${local.name}-health-check"
  check_interval_sec = var.health_check.check_interval_sec
  description        = var.health_check.description
  healthy_threshold  = var.health_check.healthy_threshold
  timeout_sec        = var.health_check.timeout_sec

  dynamic "http_health_check" {
    for_each = var.health_check.type == "http" ? [true] : []
    content {
      host               = var.health_check.host
      request_path       = var.health_check.request_path
      response           = var.health_check.response
      port               = var.health_check.port
      port_name          = var.health_check.port_name
      proxy_header       = var.health_check.proxy_header
      port_specification = var.health_check.port_specification
    }

  }
  dynamic "https_health_check" {
    for_each = var.health_check.type == "https" ? [true] : []

    content {
      host               = var.health_check.host
      request_path       = var.health_check.request_path
      response           = var.health_check.response
      port               = var.health_check.port
      port_name          = var.health_check.port_name
      proxy_header       = var.health_check.proxy_header
      port_specification = var.health_check.port_specification
    }
  }

  dynamic "tcp_health_check" {
    for_each = var.health_check.type == "tcp" ? [true] : []
    content {
      request            = var.health_check.request
      response           = var.health_check.response
      port               = var.health_check.port
      port_name          = var.health_check.port_name
      proxy_header       = var.health_check.proxy_header
      port_specification = var.health_check.port_specification
    }
  }
  ## TBD:
  # http_health_check
  #ssl_health_check
  #http2_health_check
  # grpc_health_check
  dynamic "log_config" {
    for_each = try(var.health_check.enable_log, false) ? [true] : []
    content {
      enable = true
    }
  }
}

##################################
##### Global Backend service #####
##################################
resource "google_compute_backend_service" "default_backend" {
  count = !local.regional || var.global_backend ? 1 : 0

  project                         = var.project
  name                            = local.backend_name
  description                     = var.description
  affinity_cookie_ttl_sec         = var.affinity_cookie_ttl_sec
  connection_draining_timeout_sec = var.protocol == "TCP" ? var.connection_draining_timeout_sec : null
  enable_cdn                      = var.enable_cdn
  load_balancing_scheme           = var.load_balancing_scheme
  locality_lb_policy              = var.load_balancing_scheme == "INTERNAL_SELF_MANAGED" ? var.locality_lb_policy : null
  port_name                       = contains(["EXTERNAL", "EXTERNAL_MANAGED"], var.load_balancing_scheme) && var.type == "INSTANCE_GROUP" ? var.port_name : null
  protocol                        = var.protocol
  security_policy                 = local.security_policy
  session_affinity                = var.session_affinity
  timeout_sec                     = var.timeout_sec
  custom_request_headers          = var.custom_request_headers
  custom_response_headers         = var.custom_response_headers

  health_checks = contains(["PRIVATE_SERVICE_CONNECT", "SERVERLESS", "INTERNET"], var.type) ? null : toset([google_compute_health_check.default[0].id])

  dynamic "backend" {
    for_each = var.backends

    content {
      description    = "Backend ${backend.key}"
      balancing_mode = coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE"))

      group = (var.type == "INSTANCE_GROUP"
        ? backend.value.instance_group
        : (var.type == "PRIVATE_SERVICE_CONNECT"
          ? google_compute_region_network_endpoint_group.psc_neg[backend.key].id
          : (var.type == "ZONAL_IP_PORT" || var.type == "NON_GCP_PRIVATE_IP_PORT"
            ? google_compute_network_endpoint_group.zonal_neg[backend.key].id
            : (var.type == "SERVERLESS"
              ? google_compute_region_network_endpoint_group.serverless_neg[backend.key].id
              : (var.type == "INTERNET"
                ? google_compute_global_network_endpoint_group.internet_neg[backend.key].id
              : null)
            )
          )
        )
      )

      capacity_scaler = (var.load_balancing_scheme != "INTERNAL" ? try(backend.value.capacity_scaler, 1) : null)
      max_connections = (var.load_balancing_scheme == "INTERNAL"
        ? null
        # for CONNECTION balancing mode
        : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "CONNECTION"
          ? (var.type == "INSTANCE_GROUP"
            ? (try(backend.value.max_connections, 0) > 0 || try(backend.value.max_rate_per_instance, 0) == 0
              ? try(backend.value.max_connections, 80)
              : null
            )
            : (contains(["GCP_VM_IP_PORT", "NON_GCP_PRIVATE_IP_PORT"], var.type)
              ? (try(backend.value.max_connections, 0) > 0 || try(backend.value.max_connections_per_endpoint, 0) == 0
                ? try(backend.value.max_connections, 80)
                : null
              ) : null
            )
          )
          # for UTILIZATION balancing mode
          : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "UTILIZATION"
            ? (var.type == "INSTANCE_GROUP"
              ? (try(backend.value.max_utilization, 0) == 0 && try(backend.value.max_connections, 0) > 0
                ? backend.value.max_connections
                : null
              ) : null
            ) : null
          )
        )
      )

      max_connections_per_endpoint = (var.load_balancing_scheme == "INTERNAL"
        ? null
        : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "CONNECTION" &&
          contains(["GCP_VM_IP_PORT", "NON_GCP_PRIVATE_IP_PORT"], var.type) &&
          try(backend.value.max_connections, 0) == 0 && try(backend.value.max_connections_per_endpoint, 0) > 0
          ? backend.value.max_connections_per_endpoint
          : null
        )
      )

      max_connections_per_instance = (var.load_balancing_scheme == "INTERNAL"
        ? null
        : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "UTILIZATION" && var.type == "INSTANCE_GROUP" &&
          (try(backend.value.max_utilization, 0) + try(backend.value.max_connections, 0) == 0) && try(backend.value.max_connections_per_instance, 0) > 0
          ? backend.value.max_connections_per_instance
          : null
        )
      )

      max_rate = (var.load_balancing_scheme == "INTERNAL"
        ? null
        # for RATE balancing mode
        : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "RATE"
          ? (var.type == "INSTANCE_GROUP"
            ? (try(backend.value.max_rate, 0) > 0 || try(backend.value.max_rate_per_instance, 0) == 0
              ? try(backend.value.max_rate, 80)
              : null
            )
            : (contains(["GCP_VM_IP_PORT", "NON_GCP_PRIVATE_IP_PORT"], var.type)
              ? (try(backend.value.max_rate, 0) > 0 || try(backend.value.max_rate_per_endpoint, 0) == 0
                ? try(backend.value.max_rate, 80)
                : null
              ) : null
            )
          )
          # for UTILIZATION balancing mode
          : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "UTILIZATION"
            ? (var.type == "INSTANCE_GROUP"
              ? (try(backend.value.max_utilization, 0) == 0 && try(backend.value.max_rate, 0) > 0
                ? backend.value.max_rate
                : null
              ) : null
            ) : null
          )
        )
      )

      max_rate_per_instance = (var.load_balancing_scheme == "INTERNAL"
        ? null
        # for RATE balancing mode
        : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "RATE"
          ? (var.type == "INSTANCE_GROUP"
            ? (try(backend.value.max_rate, 0) == 0 && try(backend.value.max_rate_per_instance, 0) > 0
              ? backend.value.max_rate_per_instance
              : null
            ) : null
          )
          # for UTILIZATION balancing mode
          : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "UTILIZATION"
            ? (var.type == "INSTANCE_GROUP"
              ? ((try(backend.value.max_utilization, 0) + try(backend.value.max_rate, 0)) == 0 && try(backend.value.max_rate_per_instance, 0) > 0
                ? backend.value.max_rate_per_instance
                : null
              ) : null
            )
            # for CONNECTION balancing mode
            : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "CONNECTION"
              ? (contains(["GCP_VM_IP_PORT", "NON_GCP_PRIVATE_IP_PORT"], var.type)
                ? (try(backend.value.max_connections, 0) == 0 && try(backend.value.max_rate_per_instance, 0) > 0
                  ? backend.value.max_rate_per_instance
                  : null
                ) : null
              )
              : null
            )
          )
        )
      )

      max_rate_per_endpoint = (var.load_balancing_scheme == "INTERNAL"
        ? null
        : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "RATE" &&
          contains(["GCP_VM_IP_PORT", "NON_GCP_PRIVATE_IP_PORT"], var.type) &&
          try(backend.value.max_rate, 0) == 0 && try(backend.value.max_rate_per_endpoint, 0) > 0
          ? backend.value.max_rate_per_endpoint
          : null
        )
      )

      max_utilization = (var.load_balancing_scheme == "INTERNAL"
        # for UTILIZATION balancing mode
        ? null
        : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "UTILIZATION" &&
          var.type == "INSTANCE_GROUP" && try(backend.value.max_utilization, 0) > 0
          ? backend.value.max_utilization
          : null
        )
      )
    }
  }

  dynamic "consistent_hash" {
    for_each = var.consistent_hash != {} ? [true] : []
    content {
      dynamic "http_cookie" {
        for_each = try(var.consistent_hash.dynamic, {}) != {} ? [true] : []
        content {
          dynamic "ttl" {
            for_each = try(var.consistent_hash.ttl, {}) != {} ? [true] : []
            content {
              seconds = try(var.consistent_hash.ttl.seconds, 3600)
              nanos   = try(var.consistent_hash.ttl.nanos, null)
            }
          }
          name = try(var.consistent_hash.name, "")
          path = try(var.consistent_hash.path, "")
        }
      }
      http_header_name  = try(var.consistent_hash.http_header_name, "")
      minimum_ring_size = try(var.consistent_hash.minimum_ring_size, 1024)
    }
  }

  dynamic "circuit_breakers" {
    # Allowed only when load_balancing_scheme == "INTERNAL_MANAGED"
    for_each = var.circuit_breakers != {} ? [true] : []
    content {
      max_requests_per_connection = try(var.circuit_breakers.max_requests_per_connection, null)
      max_connections             = try(var.circuit_breakers.max_connections, null)
      max_pending_requests        = try(var.circuit_breakers.max_pending_requests, null)
      max_requests                = try(var.circuit_breakers.max_requests, null)
      max_retries                 = try(var.circuit_breakers.max_retries, null)
    }
  }

  dynamic "cdn_policy" {
    for_each = var.cdn_policy != {} ? [true] : []

    content {
      signed_url_cache_max_age_sec = try(var.cdn_policy.signed_url_cache_max_age_sec, 3600)
      default_ttl                  = try(var.cdn_policy.default_ttl, null)
      max_ttl                      = try(var.cdn_policy.max_ttl, null)
      client_ttl                   = try(var.cdn_policy.client_ttl, null)
      negative_caching             = try(var.cdn_policy.negative_caching, false)
      cache_mode                   = try(var.cdn_policy.cache_mode, null)
      serve_while_stale            = try(var.cdn_policy.serve_while_stale, false)
      dynamic "cache_key_policy" {
        for_each = try(var.cdn_policy.cache_key_policy, {}) != {} ? [true] : []
        content {
          include_host           = try(var.cdn_policy.cache_key_policy.include_host, false)
          include_protocol       = try(var.cdn_policy.cache_key_policy.include_protocol, false)
          include_query_string   = try(var.cdn_policy.cache_key_policy.include_query_string, false)
          query_string_blacklist = try(var.cdn_policy.cache_key_policy.query_string_blacklist, "")
          query_string_whitelist = try(var.cdn_policy.cache_key_policy.query_string_whitelist, "")
          include_named_cookies  = try(var.cdn_policy.cache_key_policy.include_named_cookies, false)
        }
      }
      dynamic "negative_caching_policy" {
        for_each = try(var.cdn_policy.negative_caching_policy, {}) != {} ? [true] : []
        content {
          code = try(var.cdn_policy.negative_caching_policy.code, 404)
        }
      }
    }
  }

  dynamic "iap" {
    for_each = length(var.iap) > 0 ? [true] : []
    content {
      oauth2_client_id     = try(var.iap.oauth2_client_id, "")
      oauth2_client_secret = try(var.iap.oauth2_client_secret, "")
      enabled              = try(var.iap.enabled, false)
    }
  }

  dynamic "log_config" {
    for_each = var.log_config != {} ? [true] : []
    content {
      enable      = try(var.log_config.enable, false)
      sample_rate = try(var.log_config.sample_rate, 1.0)
    }
  }

  depends_on = [
    google_compute_health_check.default,
    google_compute_global_network_endpoint_group.internet_neg,
    google_compute_region_network_endpoint_group.serverless_neg
  ]
}
