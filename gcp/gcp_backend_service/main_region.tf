##########################################
#### Regional Network Endpoint Groups ####
##########################################

### Zonal NEG ### -> Declared at main_global.tf

### Internet Network Endpoint Groups ###
resource "google_compute_region_network_endpoint_group" "internet_neg" {
  for_each = { for k, v in var.backends : k => v if local.regional && var.type == "INTERNET" }

  project               = var.project
  name                  = "${replace(each.key, "_", "-")}-internet-neg"
  region                = var.region
  description           = "${local.name} internet network endpoint group"
  network_endpoint_type = length(regexall("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", each.value.domain)) > 0 ? "INTERNET_IP_PORT" : "INTERNET_FQDN_PORT"
}

resource "google_compute_region_network_endpoint" "internet_ne" {
  for_each = { for k, v in var.backends : k => v if local.regional && var.type == "INTERNET" }

  project                       = var.project
  region_network_endpoint_group = google_compute_region_network_endpoint_group.internet_neg[each.key].id
  fqdn                          = length(regexall("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", each.value.domain)) < 1 ? each.value.domain : null
  ip_address                    = length(regexall("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", each.value.domain)) > 0 ? each.value.domain : null
  port                          = each.value.external_endpoint_port

  depends_on = [
    google_compute_region_network_endpoint_group.internet_neg
  ]
}

### Serverless Network Endpoint Groups ###
resource "google_compute_region_network_endpoint_group" "serverless_neg" {
  for_each = { for k, v in var.backends : k => v if var.type == "SERVERLESS" }

  project               = var.project
  name                  = "${replace(each.key, "_", "-")}-serverless-neg"
  region                = var.region
  network_endpoint_type = var.type

  dynamic "cloud_run" {
    for_each = try(each.value.cloud_run, null) != null ? [true] : []

    content {
      service  = each.value.cloud_run.service_name
      tag      = try(each.value.cloud_run.value.tag, "")
      url_mask = try(each.value.cloud_run.value.url_mask, "")
    }
  }

  dynamic "cloud_function" {
    for_each = try(each.value.cloud_function, null) != null ? [true] : []

    content {
      function = each.value.cloud_function.function_name
      url_mask = try(each.value.cloud_function.url_mask, "")
    }
  }
}

### PSC Network Endpoint Groups ###
resource "google_compute_region_network_endpoint_group" "psc_neg" {
  for_each = { for k, v in var.backends : k => v if var.type == "PRIVATE_SERVICE_CONNECT" }

  project               = var.project
  name                  = "${replace(each.key, "_", "-")}-psc-neg"
  region                = regex("regions\\/(.*?)\\/serviceAttachments", each.value.psc_target_service)[0]
  description           = "${local.name} PSC network endpoint group"
  network_endpoint_type = "PRIVATE_SERVICE_CONNECT"
  psc_target_service    = each.value.psc_target_service
  network               = local.network
  subnetwork            = local.subnetwork
}

##################################
####### Health-checks ############
##################################
resource "google_compute_region_health_check" "default" {
  count = local.regional && !contains(["SERVERLESS", "PRIVATE_SERVICE_CONNECT", "INTERNET"], var.type) ? 1 : 0

  project            = var.project
  region             = var.region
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
      port               = var.health_check.port_name == "" ? var.health_check.port : null
      port_name          = var.health_check.port_name
      proxy_header       = var.health_check.proxy_header
      port_specification = var.health_check.port_name == "" ? var.health_check.port_specification : "USE_NAMED_PORT"
    }
  }

  dynamic "https_health_check" {
    for_each = var.health_check.type == "https" ? [true] : []
    content {
      host               = var.health_check.host
      request_path       = var.health_check.request_path
      response           = var.health_check.response
      port               = var.health_check.port_name == "" ? var.health_check.port : null
      port_name          = var.health_check.port_name
      proxy_header       = var.health_check.proxy_header
      port_specification = var.health_check.port_name == "" ? var.health_check.port_specification : "USE_NAMED_PORT"
    }
  }

  dynamic "tcp_health_check" {
    for_each = var.health_check.type == "tcp" ? [true] : []
    content {
      request            = var.health_check.request
      response           = var.health_check.response
      port               = var.health_check.port_name == "" ? var.health_check.port : null
      port_name          = var.health_check.port_name
      proxy_header       = var.health_check.proxy_header
      port_specification = var.health_check.port_name == "" ? var.health_check.port_specification : "USE_NAMED_PORT"
    }
  }

  ## TBD:
  #ssl_health_check
  #http2_health_check
  # grpc_health_check

  dynamic "log_config" {
    for_each = var.health_check.enable_log ? [true] : []
    content {
      enable = true
    }
  }
}

##################################
#### Regional Backend service ####
##################################
resource "google_compute_region_backend_service" "default_backend" {
  count = local.regional && !var.global_backend ? 1 : 0

  project                         = var.project
  name                            = local.backend_name
  description                     = var.description
  region                          = var.region
  affinity_cookie_ttl_sec         = var.session_affinity == "GENERATED_COOKIE" && var.load_balancing_scheme != "INTERNAL" ? var.affinity_cookie_ttl_sec : null
  connection_draining_timeout_sec = var.protocol == "TCP" ? var.connection_draining_timeout_sec : null
  enable_cdn                      = var.enable_cdn
  load_balancing_scheme           = var.load_balancing_scheme
  locality_lb_policy              = local.locality_lb_policy
  port_name                       = var.type == "INSTANCE_GROUP" && var.load_balancing_scheme != "INTERNAL" ? var.port_name : null
  protocol                        = var.protocol
  session_affinity                = var.session_affinity
  timeout_sec                     = var.timeout_sec
  network                         = var.load_balancing_scheme == "INTERNAL" ? local.network : null

  health_checks = contains(["SERVERLESS", "PRIVATE_SERVICE_CONNECT", "INTERNET"], var.type) ? null : toset([google_compute_region_health_check.default[0].id])

  dynamic "backend" {
    for_each = var.backends
    content {
      description    = "Backend ${backend.key}"
      balancing_mode = coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE"))
      failover       = try(backend.value.failover, false)

      group = (var.type == "INSTANCE_GROUP"
        ? backend.value.instance_group
        : (var.type == "PRIVATE_SERVICE_CONNECT"
          ? google_compute_region_network_endpoint_group.psc_neg[backend.key].id
          : (var.type == "ZONAL_IP_PORT" || var.type == "NON_GCP_PRIVATE_IP_PORT"
            ? google_compute_network_endpoint_group.zonal_neg[backend.key].id
            : (var.type == "SERVERLESS"
              ? google_compute_region_network_endpoint_group.serverless_neg[backend.key].id
              : (var.type == "INTERNET"
                ? google_compute_region_network_endpoint_group.internet_neg[backend.key].id
              : null)
            )
          )
        )
      )

      capacity_scaler = var.load_balancing_scheme != "INTERNAL" ? try(backend.value.capacity_scaler, 1.0) : null
      max_connections = (var.load_balancing_scheme == "INTERNAL"
        ? null
        # for CONNECTION balancing mode
        : (coalesce(local.balancing_mode, try(backend.balancing_mode, "RATE")) == "CONNECTION"
          ? (var.type == "INSTANCE_GROUP"
            ? (try(backend.value.max_connections, 0) > 0 || try(backend.value.max_rate_per_instance, 0) == 0
              ? try(backend.value.max_connections, 0) == 0 ? 80 : backend.value.max_connections
              : null
            )
            : (contains(["GCP_VM_IP_PORT", "NON_GCP_PRIVATE_IP_PORT"], var.type)
              ? (try(backend.value.max_connections, 0) > 0 || try(backend.value.max_connections_per_endpoint, 0) == 0
                ? try(backend.value.max_connections, 0) == 0 ? 80 : backend.value.max_connections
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
              ? try(backend.value.max_rate, 0) == 0 ? 80 : backend.value.max_rate
              : null
            )
            : (contains(["GCP_VM_IP_PORT", "NON_GCP_PRIVATE_IP_PORT"], var.type)
              ? (try(backend.value.max_rate, 0) > 0 || try(backend.value.max_rate_per_endpoint, 0) == 0
                ? try(backend.value.max_rate, 0) == 0 ? 80 : backend.value.max_rate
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
    for_each = length(var.consistent_hash) > 0 || contains(["RING_HASH", "MAGLEV"], coalesce(local.locality_lb_policy, var.locality_lb_policy)) ? [true] : []
    content {
      dynamic "http_cookie" {
        for_each = length(try(var.consistent_hash.dynamic, {})) > 0 ? [true] : []
        content {
          dynamic "ttl" {
            for_each = length(try(var.consistent_hash.ttl, {})) > 0 ? [true] : []
            content {
              seconds = try(var.consistent_hash.ttl.seconds, 3600)
              nanos   = try(var.consistent_hash.ttl.nanos, null)
            }
          }
          name = try(var.consistent_hash.name, null)
          path = try(var.consistent_hash.path, null)
        }
      }
      http_header_name  = try(var.consistent_hash.http_header_name, null)
      minimum_ring_size = try(var.consistent_hash.minimum_ring_size, 1024)
    }
  }

  dynamic "circuit_breakers" {
    # Allowed only when load_balancing_scheme == "INTERNAL_MANAGED"
    for_each = length(var.circuit_breakers) > 0 ? [true] : []
    content {
      max_requests_per_connection = try(var.circuit_breakers.max_requests_per_connection, null)
      max_connections             = try(var.circuit_breakers.max_connections, null)
      max_pending_requests        = try(var.circuit_breakers.max_pending_requests, null)
      max_requests                = try(var.circuit_breakers.max_requests, null)
      max_retries                 = try(var.circuit_breakers.max_retries, null)
    }
  }

  dynamic "cdn_policy" {
    for_each = length(var.cdn_policy) > 0 ? [true] : []

    content {
      signed_url_cache_max_age_sec = try(var.cdn_policy.signed_url_cache_max_age_sec, 3600)
      default_ttl                  = try(var.cdn_policy.default_ttl, null)
      max_ttl                      = try(var.cdn_policy.max_ttl, null)
      client_ttl                   = try(var.cdn_policy.client_ttl, null)
      negative_caching             = try(var.cdn_policy.negative_caching, false)
      cache_mode                   = try(var.cdn_policy.cache_mode, null)
      serve_while_stale            = try(var.cdn_policy.serve_while_stale, false)
      dynamic "cache_key_policy" {
        for_each = length(try(var.cdn_policy.cache_key_policy, {})) > 0 ? [true] : []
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
        for_each = length(try(var.cdn_policy.negative_caching_policy, {})) > 0 ? [true] : []
        content {
          code = try(var.cdn_policy.negative_caching_policy.code, 404)
        }
      }
    }
  }

  dynamic "failover_policy" {
    for_each = length(var.failover_policy) > 0 ? [true] : []
    content {
      disable_connection_drain_on_failover = try(var.failover_policy.disable_connection_drain_on_failover, false)
      drop_traffic_if_unhealthy            = try(var.failover_policy.drop_traffic_if_unhealthy, false)
      failover_ratio                       = try(var.failover_policy.failover_ratio, null)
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
    for_each = length(var.log_config) > 0 ? [true] : []
    content {
      enable      = try(var.log_config.enable, false)
      sample_rate = try(var.log_config.sample_rate, 1.0)
    }
  }

  depends_on = [
    google_compute_health_check.default,
    google_compute_region_network_endpoint_group.psc_neg,
    google_compute_network_endpoint_group.zonal_neg
  ]
}
