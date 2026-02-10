locals {
  self_ip_address    = var.ip_address_name != "" ? data.google_compute_address.lb_ip_address[0].address : var.ip_address
  created_ip_address = var.create_address ? module.lb_ip_address[0].address : null
  lb_ip_address      = local.self_ip_address != "" ? local.self_ip_address : local.created_ip_address

  backends_id = concat(
    [for key, backend in var.url_map : backend.service],
    [for key, backend in var.serverless_backends : module.serverless_backend[key].id]
  )

  default_service = length(local.backends_id) > 0 ? local.backends_id[0] : null

  forwarding_rule_target = (
    var.https
    ? google_compute_region_target_https_proxy.https[0].id
    : google_compute_region_target_http_proxy.http[0].id
  )

  url_map = {
    for obj in distinct([
      for key, value in var.url_map : {
        name         = replace(value.domain, ".", "-")
        domain       = value.domain
        path_matcher = "serverles-${uuidv5("dns", value.domain)}-path-matcher"
        rules = distinct([
          for k, v in var.url_map : {
            path_rules = v.path_rules
            service    = v.service
          } if v.domain == value.domain && v.tenant == value.tenant
        ])
      }
    ]) : obj.name => obj
  }
}

######################################
##### Create Internal Private IP #####
######################################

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
  network      = var.network
  subnetwork   = var.subnetwork
}

#############################
##### Create SSL Policy #####
#############################

module "default_ssl_policy" {
  source = "../gcp_ssl_policy"

  count = var.create_ssl_policy && var.https ? 1 : 0

  project         = var.project
  name            = "${var.name}-lb-regional-ssl-policy"
  region          = var.region
  description     = "Regional SSL Policy For ${title(replace(var.name, "-", " "))} Load Balancer"
  profile         = try(var.ssl_policy_settings.profile, "COMPATIBLE")
  min_tls_version = try(var.ssl_policy_settings.min_tls_version, "TLS_1_2")
  custom_features = try(var.ssl_policy_settings.custom_features, [])
}

##############################################
##### Create Serverless backend services #####
##############################################

module "serverless_backend" {
  source = "../gcp_backend_service_legacy"

  for_each = var.serverless_backends

  project                         = var.project
  name                            = each.key
  service_name                    = each.value.service_name
  serverless_type                 = each.value.serverless_type
  type                            = "SERVERLESS"
  region                          = try(each.value.region, "") != "" ? each.value.region : var.region
  session_affinity                = try(each.value.session_affinity, "NONE")
  affinity_cookie_ttl_sec         = try(each.value.affinity_cookie_ttl_sec, 0)
  connection_draining_timeout_sec = try(each.value.connection_draining_timeout_sec, 300)
  enable_log                      = try(each.value.enable_log, true)
  sample_rate                     = try(each.value.sample_rate, 1.0)
  timeout_sec                     = try(each.value.timeout_sec, 30)
}

####################################################
##### Create Internal HTTP/HTTPS Load Balancer #####
####################################################

resource "google_compute_region_url_map" "default" {
  project     = var.project
  region      = var.region
  name        = "${var.name}-${var.https ? "https" : "http"}-lb"
  description = "${title(replace(var.name, "-", " "))} ${var.https ? "HTTPS" : "HTTP"} Regional Internal Load Balancer"

  default_service = var.default_service != "" ? var.default_service : local.default_service

  // Rules by url map input
  dynamic "host_rule" {
    for_each = local.url_map

    content {
      hosts        = [host_rule.value.domain]
      path_matcher = host_rule.value.path_matcher
    }
  }

  dynamic "path_matcher" {
    for_each = local.url_map

    content {
      name = path_matcher.value.path_matcher
      default_service = (length([for k, v in path_matcher.value.rules : true if length(v.path_rules) == 0]) > 0
        ? [for k, v in path_matcher.value.rules : v.service if length(v.path_rules) == 0][0]
        : (var.default_service != ""
          ? var.default_service
          : path_matcher.value.rules[0].service
        )
      )

      dynamic "path_rule" {
        for_each = distinct([for k, v in path_matcher.value.rules : v.path_rules if length(v.path_rules) > 0])

        content {
          paths   = path_rule.value
          service = [for k, v in path_matcher.value.rules : v.service if path_rule.value == v.path_rules][0]
        }
      }
    }
  }

  // Rules for Serverless Backends
  dynamic "host_rule" {
    for_each = var.serverless_backends

    content {
      hosts        = [host_rule.value.domain]
      path_matcher = "${host_rule.key}-serverless-path-matcher"
    }
  }

  dynamic "path_matcher" {
    for_each = var.serverless_backends

    content {
      name = "${path_matcher.key}-serverless-path-matcher"
      default_service = (
        length(try(path_matcher.value.path_rules, [])) > 0 && var.default_service != ""
        ? var.default_service
        : "https://www.googleapis.com/compute/v1/projects/${var.project}/regions/${var.region}/backendServices/${path_matcher.value.name}-serverless-backend"
      )

      dynamic "path_rule" {
        for_each = length(try(path_matcher.value.path_rules, [])) > 0 ? [true] : []

        content {
          service = "https://www.googleapis.com/compute/v1/projects/${var.project}/regions/${var.region}/backendServices/${path_matcher.value.name}-serverless-backend" # module.serverless_backends[path_matcher.key].id
          paths   = path_matcher.value.path_rules
        }
      }
    }
  }
}

resource "google_compute_region_target_https_proxy" "https" {
  count = var.https ? 1 : 0

  # provider = google-beta

  project     = var.project
  name        = "${var.name}-https-proxy"
  region      = var.region
  description = "${title(replace(var.name, "-", " "))} Internal Load Balancer HTTPS Proxy"
  url_map     = google_compute_region_url_map.default.self_link

  ssl_certificates = var.ssl_certificates
  ssl_policy       = var.create_ssl_policy ? module.default_ssl_policy[0].self_link : var.ssl_policy

  depends_on = [
    google_compute_region_url_map.default,
    module.default_ssl_policy
  ]
}

resource "google_compute_region_target_http_proxy" "http" {
  count = var.https ? 0 : 1

  # provider = google-beta

  project     = var.project
  name        = "${var.name}-http-proxy"
  region      = var.region
  description = "${title(replace(var.name, "-", " "))} Internal Load Balancer HTTP Proxy"
  url_map     = google_compute_region_url_map.default.self_link

  depends_on = [
    google_compute_region_url_map.default
  ]
}

resource "google_compute_forwarding_rule" "default" {
  # provider = google-beta

  project     = var.project
  name        = "${var.name}-${var.https ? "https" : "http"}-forwarding-rule"
  region      = var.region
  description = "${title(replace(var.name, "-", " "))} Internal Load Balancer ${var.https ? "HTTPS" : "HTTP"} Forwarding Rule"
  labels      = var.labels

  target                = local.forwarding_rule_target
  network               = var.network
  subnetwork            = var.subnetwork
  allow_global_access   = var.allow_global_access
  ip_address            = local.lb_ip_address
  ip_protocol           = "TCP"
  load_balancing_scheme = "INTERNAL_MANAGED"
  port_range            = var.https ? "443" : "80"

  lifecycle {
    ignore_changes = [
      allow_global_access
    ]
  }

  depends_on = [
    google_compute_region_target_https_proxy.https,
    google_compute_region_target_http_proxy.http,
    module.lb_ip_address
  ]
}
