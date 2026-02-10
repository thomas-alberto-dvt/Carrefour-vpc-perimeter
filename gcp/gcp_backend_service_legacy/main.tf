locals {
  name     = var.name != "" ? var.name : "carrefour"
  regional = var.region != "" && var.load_balancing_scheme != "EXTERNAL"

  internet_group   = var.type == "INTERNET" ? google_compute_global_network_endpoint_group.default[0].id : ""
  gce_group        = var.type == "GCE" ? google_compute_network_endpoint_group.gce_neg[0].id : ""
  serverless_group = var.type == "SERVERLESS" ? google_compute_region_network_endpoint_group.serverless_neg[0].id : ""
  group            = "${local.internet_group}${local.gce_group}${local.serverless_group}"

  security_policy_id = length(regexall("^projects/${var.project}/global/securityPolicies/.{1,}$", var.security_policy)) > 0 ? var.security_policy : "projects/${var.project}/global/securityPolicies/${var.security_policy}"
  security_policy    = var.security_policy != "" ? local.security_policy_id : null

  backend_name = {
    GCE        = "gce"
    INTERNET   = "internet"
    SERVERLESS = "serverless"
  }
}

##########################################
##### Create Network Endpoint Groups #####
##########################################

# Internet Network Endpoint Groups
resource "google_compute_global_network_endpoint_group" "default" {
  count = var.type == "INTERNET" ? 1 : 0

  project               = var.project
  name                  = "${local.name}-internet-neg"
  description           = "${local.name} internet network endpoint group"
  network_endpoint_type = length(regexall("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", var.domain)) > 0 ? "INTERNET_IP_PORT" : "INTERNET_FQDN_PORT"
  default_port          = 443
}

resource "google_compute_global_network_endpoint" "default" {
  count = var.type == "INTERNET" ? 1 : 0

  project                       = var.project
  global_network_endpoint_group = google_compute_global_network_endpoint_group.default[0].id
  fqdn                          = length(regexall("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", var.domain)) < 1 ? var.domain : null
  ip_address                    = length(regexall("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", var.domain)) > 0 ? var.domain : null
  port                          = var.port

  depends_on = [
    google_compute_global_network_endpoint_group.default
  ]
}

# GCE Network Endpoint Groups
resource "google_compute_network_endpoint_group" "gce_neg" {
  count = var.type == "GCE" ? 1 : 0

  project               = var.project
  name                  = "${local.name}-gce-neg"
  description           = "${local.name} google compute engine endpoint group"
  default_port          = 443
  network_endpoint_type = "GCE_VM_IP_PORT"
  network               = var.network
  subnetwork            = var.subnetwork != "" ? var.subnetwork : null
  zone                  = var.zone != "" ? var.zone : null
}

resource "google_compute_network_endpoint" "gce_ne" {
  count = var.type == "GCE" ? 1 : 0

  network_endpoint_group = google_compute_network_endpoint_group.gce_neg[0].id
  instance               = var.instance
  ip_address             = var.instance_ip
  port                   = var.port
  zone                   = var.zone != "" ? var.zone : null

  depends_on = [
    google_compute_network_endpoint_group.gce_neg
  ]
}

# Serverless Network Endpoint Groups
resource "google_compute_region_network_endpoint_group" "serverless_neg" {
  count = var.type == "SERVERLESS" ? 1 : 0

  project               = var.project
  name                  = "${var.name}-${local.backend_name[var.type]}-neg"
  region                = var.region
  network_endpoint_type = var.type

  dynamic "cloud_run" {
    for_each = var.serverless_type == "cloudrun" ? [true] : []

    content {
      service = var.service_name
    }
  }

  dynamic "cloud_function" {
    for_each = var.serverless_type == "function" ? [true] : []

    content {
      function = var.service_name
    }
  }
}

# Create Health Checks for endpoints
resource "google_compute_health_check" "gce_healthcheck" {
  count = var.type == "GCE" ? 1 : 0

  name = "${local.name}-tcp-health-check"

  https_health_check {
    port_specification = "USE_FIXED_PORT"
    port               = var.port
  }
}

##################################
##### Create backend service #####
##################################

resource "google_compute_backend_service" "default_backend" {
  count = local.regional ? 0 : 1

  project               = var.project
  name                  = "${local.name}-${local.backend_name[var.type]}-backend"
  description           = "${title(replace(var.name, "-", " "))} ${title(local.backend_name[var.type])} Backend Service"
  load_balancing_scheme = var.load_balancing_scheme
  port_name             = var.type != "SERVERLESS" ? var.port_name : null
  protocol              = var.protocol
  health_checks         = var.type == "GCE" ? [google_compute_health_check.gce_healthcheck[0].id] : null

  session_affinity                = var.session_affinity
  affinity_cookie_ttl_sec         = var.session_affinity == "GENERATED_COOKIE" ? var.affinity_cookie_ttl_sec : null
  connection_draining_timeout_sec = var.connection_draining_timeout_sec
  timeout_sec                     = var.type != "SERVERLESS" ? var.timeout_sec : null
  custom_request_headers          = var.custom_request_headers
  custom_response_headers         = var.custom_response_headers
  security_policy                 = local.security_policy

  backend {
    group = local.group
  }

  dynamic "log_config" {
    for_each = var.enable_log ? [true] : []

    content {
      enable      = true
      sample_rate = var.sample_rate
    }
  }

  depends_on = [
    google_compute_global_network_endpoint_group.default,
    google_compute_region_network_endpoint_group.serverless_neg,
    google_compute_network_endpoint_group.gce_neg,
    google_compute_health_check.gce_healthcheck
  ]
}

resource "google_compute_region_backend_service" "default_backend" {
  count = local.regional ? 1 : 0

  project               = var.project
  name                  = "${local.name}-${local.backend_name[var.type]}-backend"
  region                = var.region
  description           = "${title(replace(var.name, "-", " "))} ${title(local.backend_name[var.type])} Backend Service"
  load_balancing_scheme = var.load_balancing_scheme
  port_name             = var.type != "SERVERLESS" ? var.port_name : null
  protocol              = var.protocol
  health_checks         = var.type == "GCE" ? [google_compute_health_check.gce_healthcheck[0].id] : null


  session_affinity                = var.session_affinity
  affinity_cookie_ttl_sec         = var.session_affinity == "GENERATED_COOKIE" ? var.affinity_cookie_ttl_sec : null
  connection_draining_timeout_sec = var.connection_draining_timeout_sec
  timeout_sec                     = var.type != "SERVERLESS" ? var.timeout_sec : null

  backend {
    group          = local.group
    balancing_mode = "UTILIZATION"
  }

  dynamic "log_config" {
    for_each = var.enable_log ? [true] : []

    content {
      enable      = true
      sample_rate = var.sample_rate
    }
  }

  depends_on = [
    google_compute_region_network_endpoint_group.serverless_neg,
    google_compute_network_endpoint_group.gce_neg,
    google_compute_health_check.gce_healthcheck
  ]
}
