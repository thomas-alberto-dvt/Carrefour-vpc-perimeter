locals {
  load_balancing_scheme = upper(var.facing) == "EXTERNAL" ? "EXTERNAL_MANAGED" : (upper(var.facing) == "EXTERNAL_CLASSIC" ? "EXTERNAL" : "INTERNAL_MANAGED")

  global = var.region == "" || var.global
  name   = "${var.name}-app-${local.global ? "global" : "region"}-${contains(["EXTERNAL", "EXTERNAL_CLASSIC"], upper(var.facing)) ? "x" : "i"}lb"

  lb_ip_address = (var.ip_address_name != ""
    ? (local.global
      ? data.google_compute_global_address.lb_ip_address[0].address
      : data.google_compute_address.lb_ip_address[0].address
    )
    : (var.ip_address != ""
      ? var.ip_address
      : module.lb_ip_address[0].address
    )
  )

  network = (length(regexall("^projects/.{1,}/global/networks/.{1,}$", var.network)) > 0
    ? var.network
    : "projects/${var.project}/global/networks/${var.network}"
  )

  subnetwork = (length(regexall("^projects/.{1,}/regions/.{1,}/subnetworks/.{1,}$", var.subnetwork)) > 0
    ? var.subnetwork
    : "projects/${var.project}/regions/${var.region}/subnetworks/${var.subnetwork}"
  )

  create_ssl_policy = (var.ssl_policy == "" && !try(var.ssl_policy_settings.disable, false))

  certificate_manager_tag = substr(var.certificate_manager_tag == "" ? local.name : var.certificate_manager_tag, 0, 15)
  certificate_manager_map = (var.use_ssl_certificates == false
    ? (var.certificate_manager_map == "" && local.target_proxy_type == "https"
      ? module.certificate_manager_map.0.id
      : (length(regexall("^projects/${var.project}/locations/global/certificateMaps/.{1,}$", var.certificate_manager_map)) == 0
        ? "projects/${var.project}/locations/global/certificateMaps/${var.certificate_manager_map}"
        : var.certificate_manager_map
      )
    )
    : ""
  )

  backend_services_id = [for key, backend in var.backend_services : module.backend_service[key].id]
  target_proxy_type = (
    !local.global && local.load_balancing_scheme == "INTERNAL_MANAGED" && upper(var.target_protocol) == "HTTPS"
    ? "region_https"
    : (!local.global && local.load_balancing_scheme == "INTERNAL_MANAGED" && upper(var.target_protocol) == "HTTP"
      ? "region_http"
      : (local.global && upper(var.target_protocol) == "HTTPS"
        ? "https"
        : (local.global && upper(var.target_protocol) == "HTTP"
          ? "http"
          : null
        )
      )
    )
  )

  target_proxy_id = (
    local.target_proxy_type == "region_https"
    ? google_compute_region_target_https_proxy.default[0].id
    : (local.target_proxy_type == "region_http"
      ? google_compute_region_target_http_proxy.default[0].id
      : (local.target_proxy_type == "https"
        ? google_compute_target_https_proxy.default[0].id
        : (local.target_proxy_type == "http"
          ? google_compute_target_http_proxy.default[0].id
          : null
        )
      )
    )
  )

  default_service_set = [for key, backend in var.backend_services : module.backend_service[key].id if try(var.backend_services[key].default, false)]
  default_service = (var.default_url != ""
    ? module.default_global_backend[0].id
    : (length(local.default_service_set) > 0
      ? local.default_service_set[0]
      : local.backend_services_id[0]
    )
  )
}

####################################################################
#####                        IP address                        #####
####################################################################
data "google_compute_global_address" "lb_ip_address" {
  count = var.ip_address_name != "" && local.global ? 1 : 0

  project = var.project
  name    = var.ip_address_name
}

data "google_compute_address" "lb_ip_address" {
  count = var.ip_address_name != "" && !local.global ? 1 : 0

  project = var.project
  region  = var.region
  name    = var.ip_address_name
}

module "lb_ip_address" {
  source = "../gcp_ip_address"

  count = "${var.ip_address_name}${var.ip_address}" == "" ? 1 : 0

  project = var.project

  name   = "${local.name}-ip"
  region = var.region

  address_type = local.global ? "EXTERNAL" : "INTERNAL"
  network      = local.global ? "" : local.network
  subnetwork   = local.global ? "" : local.subnetwork
  global_ip    = local.global
  purpose      = contains(["EXTERNAL", "EXTERNAL_CLASSIC"], upper(var.facing)) ? "" : "SHARED_LOADBALANCER_VIP"
}

####################################################################
#####                     Backend Services                     #####
####################################################################
module "default_global_backend" {
  source = "../gcp_backend_service"

  count = var.default_url != "" && local.global ? 1 : 0

  project = var.project
  name    = "${local.name}-default"
  # network               = local.network
  # subnetwork            = local.subnetwork
  type                  = "INTERNET"
  protocol              = "HTTPS"
  load_balancing_scheme = local.load_balancing_scheme
  backends = {
    "${local.name}-default" = {
      capacity_scaler        = 1
      domain                 = var.default_url
      external_endpoint_port = 443
    }
  }
}

module "backend_service" {
  source = "../gcp_backend_service"

  for_each = var.backend_services

  project        = var.project
  name           = "${var.name}-${replace(each.key, "_", "-")}"
  region         = local.global ? "" : var.region
  global_backend = local.global
  network        = local.network
  subnetwork = (length(regexall("^projects/.{1,}/regions/.{1,}/subnetworks/.{1,}$", var.subnetwork)) > 0
    ? var.subnetwork
    : (each.value.type == "PRIVATE_SERVICE_CONNECT"
      ? "projects/${var.project}/regions/${regex("regions\\/(.*?)\\/serviceAttachments", each.value.backends[keys(each.value.backends)[0]].psc_target_service)[0]}/subnetworks/${var.subnetwork}"
      : "projects/${var.project}/regions/${var.region}/subnetworks/${var.subnetwork}"
    )
  )
  type                            = each.value.type
  protocol                        = each.value.protocol
  connection_draining_timeout_sec = each.value.connection_draining_timeout_sec
  session_affinity                = each.value.session_affinity
  affinity_cookie_ttl_sec         = each.value.affinity_cookie_ttl_sec
  load_balancing_scheme           = local.load_balancing_scheme
  locality_lb_policy              = each.value.locality_lb_policy
  timeout_sec                     = each.value.timeout_sec
  port                            = each.value.port
  port_name                       = try(each.value.port_name, "https")
  destination_port                = each.value.destination_port
  security_policy                 = each.value.security_policy
  custom_request_headers          = each.value.custom_request_headers
  custom_response_headers         = each.value.custom_response_headers

  backends = each.value.backends
  health_check = merge({
    type = contains(["HTTP", "HTTPS"], upper(each.value.protocol)) ? lower(each.value.protocol) : "tcp"
    },
    each.value.health_check
  )

  consistent_hash  = each.value.consistent_hash
  circuit_breakers = each.value.circuit_breakers
  cdn_policy       = each.value.cdn_policy
  failover_policy  = each.value.fail_over_policy
  iap              = each.value.iap
  log_config       = each.value.log_config
}

####################################################################
#####    SSL Managed Certificates & Certificate Manager Map    #####
####################################################################
module "managed_ssl_certificate" {
  source = "../gcp_managed_ssl_certificate"

  count = var.use_ssl_certificates && var.use_managed_certificates ? 1 : 0

  project               = var.project
  name                  = "${local.name}-crt"
  recreable_certificate = true

  domains = { for domain in var.domains : domain.domain => domain }
}

module "certificate_manager_map" {
  source = "../gcp_certificate_manager_map"

  count = !var.use_ssl_certificates && var.certificate_manager_map == "" && local.target_proxy_type == "https" ? 1 : 0

  project = var.project
  name    = "${local.name}-certificate-map"
  labels  = var.labels
}

module "managed_certificate_manager_certificate" {
  source = "../gcp_certificate_manager_certificate"

  for_each = !var.use_ssl_certificates && var.use_managed_certificates ? { for domain in var.domains : domain => domain } : {}

  project   = var.project
  name      = replace("${substr(local.certificate_manager_tag, 0, 3)}-${uuidv5("dns", each.key)}-crt", "--", "-")
  map_entry = true
  map_name  = split("/", local.certificate_manager_map)[5]
  labels    = var.labels
  domains   = [each.key]
}

module "self_certificate_manager_certificate" {
  source = "../gcp_certificate_manager_certificate"

  for_each = !var.use_ssl_certificates && var.use_managed_certificates ? var.certificates : {}

  project        = var.project
  name           = replace("${substr(local.certificate_manager_tag, 0, 3)}-${uuidv5("dns", replace("${each.key}/${each.value}", "/", "."))}-certificate", "--", "-")
  map_entry      = true
  map_name       = split("/", local.certificate_manager_map)[5]
  labels         = var.labels
  certificate_id = each.value
  domains        = [each.key]
}

####################################################################
#####                        SSL Policy                        #####
####################################################################

module "default_ssl_policy" {
  source = "../gcp_ssl_policy"

  count = local.create_ssl_policy ? 1 : 0

  project         = var.project
  name            = "${local.name}-ssl-policy"
  region          = local.global ? "" : var.region
  description     = "Regional SSL Policy For ${title(replace(var.name, "-", " "))} Load Balancer"
  profile         = try(var.ssl_policy_settings.profile, "COMPATIBLE")
  min_tls_version = try(var.ssl_policy_settings.min_tls_version, "TLS_1_2")
}
