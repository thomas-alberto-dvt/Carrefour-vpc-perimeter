locals {
  self_ip_address    = var.ip_address_name != "" ? data.google_compute_global_address.lb_ip_address.0.address : var.ip_address
  created_ip_address = var.create_address ? module.lb_ip_address.0.address : null
  lb_ip_address      = local.self_ip_address != "" ? local.self_ip_address : local.created_ip_address

  certificate_manager_tag = substr(var.certificate_manager_tag == "" ? var.name : var.certificate_manager_tag, 0, 15)
  certificate_manager_map = (var.use_ssl_certificates == false
    ? (var.certificate_manager_map == ""
      ? module.certificate_manager_map.0.id
      : (length(regexall("^projects/${var.project}/locations/global/certificateMaps/.{1,}$", var.certificate_manager_map)) == 0
        ? "projects/${var.project}/locations/global/certificateMaps/${var.certificate_manager_map}"
        : var.certificate_manager_map
      )
    )
    : ""
  )

  ssl_policy_id = length(regexall("^projects/${var.project}/global/securityPolicies/.{1,}$", var.ssl_policy)) > 0 ? var.ssl_policy : "projects/${var.project}/global/sslPolicies/${var.ssl_policy}"
  ssl_policy    = var.ssl_policy != "" ? local.ssl_policy_id : null

  security_policy_id = length(regexall("^projects/${var.project}/global/securityPolicies/.{1,}$", var.security_policy)) > 0 ? var.security_policy : "projects/${var.project}/global/securityPolicies/${var.security_policy}"
  security_policy    = var.security_policy != "" ? local.security_policy_id : ""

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

#####################################
##### Create External Public IP #####
#####################################

data "google_compute_global_address" "lb_ip_address" {
  count = var.ip_address_name != "" ? 1 : 0

  project = var.project
  name    = var.ip_address_name
}

module "lb_ip_address" {
  source = "../gcp_ip_address"

  count = var.create_address ? 1 : 0

  project = var.project

  name      = "${var.name}-lb-ip"
  global_ip = true
}

#############################
##### Create SSL Policy #####
#############################

module "default_ssl_policy" {
  source = "../gcp_ssl_policy"

  count = var.create_ssl_policy ? 1 : 0

  project         = var.project
  name            = "${var.name}-lb-ssl-policy"
  description     = "SSL Policy For ${title(replace(var.name, "-", " "))} Load Balancer"
  min_tls_version = try(var.ssl_policy_settings.min_tls_version, "TLS_1_2")
  profile         = try(var.ssl_policy_settings.profile, "COMPATIBLE")
  custom_features = try(var.ssl_policy_settings.custom_features, [])
}

##########################################
##### Create SSL Managed Certificate #####
##########################################

module "managed_ssl_certificate" {
  source = "../gcp_managed_ssl_certificate"

  count = var.use_ssl_certificates && var.use_managed_certificates ? 1 : 0

  project               = var.project
  name                  = "${var.name}-certificate"
  recreable_certificate = true

  domains = distinct(concat([for key, value in var.serverless_backends : value.domain if try(value.self_managed_certificate, false) == false]))
}

module "certificate_manager_map" {
  source = "../gcp_certificate_manager_map"

  count = var.certificate_manager_map == "" && var.use_ssl_certificates == false ? 1 : 0

  project = var.project
  name    = "${var.name}-certificate-map"
  labels  = var.labels
}

module "managed_certificate_manager_certificate" {
  source = "../gcp_certificate_manager_certificate"

  for_each = (var.use_ssl_certificates == false && var.use_managed_certificates
    ? toset(distinct(concat(
      [for key, value in var.serverless_backends : value.domain if try(value.self_managed_certificate, false) == false],
      [for key, value in var.bucket_backends : value.domain if try(value.self_managed_certificate, false) == false]
    )))
    : toset([])
  )

  project   = var.project
  name      = replace("${substr(local.certificate_manager_tag, 0, 3)}-${uuidv5("dns", each.value)}-certificate", "--", "-")
  map_entry = true
  map_name  = split("/", local.certificate_manager_map)[5]
  labels    = var.labels
  domains   = [each.value]
}

module "self_certificate_manager_certificate" {
  source = "../gcp_certificate_manager_certificate"

  for_each = var.use_ssl_certificates == false ? var.certificates : {}

  project        = var.project
  name           = replace("${substr(local.certificate_manager_tag, 0, 3)}-${uuidv5("dns", replace("${each.key}/${each.value}", "/", "."))}-certificate", "--", "-")
  map_entry      = true
  map_name       = split("/", local.certificate_manager_map)[5]
  labels         = var.labels
  certificate_id = each.value
  domains        = [each.key]
}

###################################
##### Create backend services #####
###################################

module "default_backend" {
  source = "../gcp_backend_service_legacy"

  count = var.create_default_url ? 1 : 0

  project         = var.project
  name            = "${var.name}-default"
  type            = "INTERNET"
  domain          = coalesce(var.default_url, "carrefour.es")
  security_policy = local.security_policy
  enable_log      = true
}

module "serverless_backend" {
  source = "../gcp_backend_service_legacy"

  for_each = var.serverless_backends

  project                         = var.project
  name                            = each.key
  service_name                    = each.value.service_name
  serverless_type                 = each.value.serverless_type
  type                            = "SERVERLESS"
  region                          = coalesce(try(each.value.region, ""), var.region)
  session_affinity                = try(each.value.session_affinity, "NONE")
  affinity_cookie_ttl_sec         = try(each.value.affinity_cookie_ttl_sec, 0)
  connection_draining_timeout_sec = try(each.value.connection_draining_timeout_sec, 300)
  enable_log                      = try(each.value.enable_log, true)
  sample_rate                     = try(each.value.sample_rate, 1.0)
  timeout_sec                     = try(each.value.timeout_sec, 30)
}

module "bucket_backend" {
  source = "../gcp_backend_bucket"

  for_each = var.bucket_backends

  project                 = var.project
  name                    = each.key
  bucket_name             = each.value.bucket_name
  compression_mode        = try(each.value.compression_mode, "DISABLED")
  custom_response_headers = try(each.value.custom_response_headers, [])
  edge_security_policy    = try(each.value.edge_security_policy, "")
}

###############################################
##### Create External HTTPS Load Balancer #####
###############################################

resource "google_compute_url_map" "https" {
  project         = var.project
  name            = "${var.name}-https-lb"
  description     = "${title(replace(var.name, "-", " "))} HTTPS Global External Load Balancer"
  default_service = var.create_default_url ? module.default_backend.0.self_link : null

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
        : (var.create_default_url
          ? module.default_backend.0.self_link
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

  // Rules for Serverless Backendos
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
        length(try(path_matcher.value.path_rules, [])) > 0 && var.create_default_url
        ? module.default_backend.0.self_link
        : module.serverless_backend[path_matcher.key].id # "https://www.googleapis.com/compute/v1/projects/${var.project}/global/backendServices/${path_matcher.value.name}-serverless-backend" # 
      )

      dynamic "path_rule" {
        for_each = length(try(path_matcher.value.path_rules, [])) > 0 ? [true] : []

        content {
          service = module.serverless_backend[path_matcher.key].id # "https://www.googleapis.com/compute/v1/projects/${var.project}/global/backendServices/${path_matcher.value.name}-serverless-backend" # 
          paths   = path_matcher.value.path_rules
        }
      }
    }
  }

  // Rules for bucket backends
  dynamic "host_rule" {
    for_each = var.bucket_backends

    content {
      hosts        = [host_rule.value.domain]
      path_matcher = "${host_rule.key}-bucket-path-matcher"
    }
  }

  dynamic "path_matcher" {
    for_each = var.bucket_backends

    content {
      name = "${path_matcher.key}-bucket-path-matcher"
      default_service = (
        length(try(path_matcher.value.path_rules, [])) > 0 && var.create_default_url
        ? module.default_backend.0.self_link
        : module.bucket_backend[path_matcher.key].id
      )

      dynamic "path_rule" {
        for_each = length(try(path_matcher.value.path_rules, [])) > 0 ? [true] : []

        content {
          service = module.bucket_backend[path_matcher.key].id
          paths   = path_matcher.value.path_rules
        }
      }
    }
  }

  depends_on = [
    module.default_backend,
    module.serverless_backend,
    module.bucket_backend
  ]
}

resource "google_compute_target_https_proxy" "https" {
  project     = var.project
  name        = "${var.name}-https-proxy"
  description = "${title(replace(var.name, "-", " "))} Load Balancer HTTPS Proxy"
  url_map     = google_compute_url_map.https.self_link
  proxy_bind  = null

  certificate_map  = var.use_ssl_certificates ? null : "//certificatemanager.googleapis.com/${local.certificate_manager_map}"
  ssl_certificates = var.use_ssl_certificates ? concat(module.managed_ssl_certificate[*].self_link, var.ssl_certificates) : []
  ssl_policy       = var.create_ssl_policy ? module.default_ssl_policy.0.self_link : local.ssl_policy

  depends_on = [
    google_compute_url_map.https,
    module.default_ssl_policy
  ]
}

resource "google_compute_global_forwarding_rule" "https" {
  # provider = google-beta

  project     = var.project
  name        = "${var.name}-https-forwarding-rule"
  description = "${title(replace(var.name, "-", " "))} Load Balancer HTTPS Forwarding Rule"
  labels      = var.labels

  target                = google_compute_target_https_proxy.https.id
  ip_address            = local.lb_ip_address
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL"
  port_range            = "443"

  depends_on = [
    google_compute_target_https_proxy.https,
    module.lb_ip_address
  ]
}

###########################################################
##### Create HTTP Load Balancer for https redirection #####
###########################################################

resource "google_compute_url_map" "http_https_redirect" {
  count = var.create_https_redirection ? 1 : 0

  project     = var.project
  name        = "${var.name}-redirect-lb"
  description = "${title(replace(var.name, "-", " "))} HTTP Global External Load Balancer HTTPS Redirector"

  default_url_redirect {
    https_redirect         = true
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
    strip_query            = false
  }
}

resource "google_compute_target_http_proxy" "http_https_redirect" {
  count = var.create_https_redirection ? 1 : 0

  project     = var.project
  name        = "${var.name}-redirect-proxy"
  description = "${title(replace(var.name, "-", " "))} Load Balancer HTTP Proxy"
  url_map     = google_compute_url_map.http_https_redirect.0.self_link

  depends_on = [
    google_compute_url_map.http_https_redirect
  ]
}

resource "google_compute_global_forwarding_rule" "http_https_redirect" {
  count = var.create_https_redirection ? 1 : 0

  # provider = google-beta

  project     = var.project
  name        = "${var.name}-redirect-fwd-rule"
  description = "${title(replace(var.name, "-", " "))} Load Balancer HTTP Forwarding Rule"
  labels      = var.labels

  target                = google_compute_target_http_proxy.http_https_redirect.0.id
  ip_address            = local.lb_ip_address
  ip_protocol           = "TCP"
  port_range            = "80"
  load_balancing_scheme = "EXTERNAL"

  depends_on = [
    module.lb_ip_address,
    google_compute_target_http_proxy.http_https_redirect
  ]
}
