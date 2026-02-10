##############################################
##### Create HTTP Regional Load Balancer #####
##############################################
resource "google_compute_region_url_map" "default" {
  count = !local.global ? 1 : 0

  project     = var.project
  region      = var.region
  name        = local.name
  description = "${title(replace(var.name, "-", " "))} ${contains(["EXTERNAL", "EXTERNAL_CLASSIC"], upper(var.facing)) ? "External" : "Internal"} Regional HTTPS Load Balancer"

  default_service = local.default_service

  dynamic "host_rule" {
    for_each = try(var.url_map.host_rules, [])

    content {
      hosts        = toset(flatten([host_rule.value.domain]))
      path_matcher = host_rule.value.path_matcher
    }
  }

  dynamic "path_matcher" {
    for_each = try(var.url_map.path_matchers, [])

    content {
      name        = path_matcher.value.name
      description = try(path_matcher.value.description, "")
      default_service = (try(path_matcher.value.default_service, "") != ""
        ? module.backend_service[path_matcher.value.default_service].id
        : module.default_global_backend[0].id
      )

      dynamic "path_rule" {
        for_each = distinct([for k, v in try(path_matcher.value.path_rule, {}) : v if length(try(v.paths, [])) > 0 && try(v.service, "") != ""])

        content {
          paths   = toset(flatten([path_rule.value.paths]))
          service = [for s in local.backend_services_id : s if can(regex(".*${path_rule.value.service}.*", s))][0]

          dynamic "route_action" {
            for_each = length(try(path_rule.value.route_action, {})) > 0 ? [path_rule.value.route_action] : []

            content {
              dynamic "cors_policy" {
                for_each = length(try(route_action.value.cors_policy, {})) > 0 ? [route_action.value.cors_policy] : []

                content {
                  allow_credentials    = try(cors_policy.value.allow_credentials, false)
                  allow_headers        = try(cors_policy.value.allow_headers, [""])
                  allow_methods        = try(cors_policy.value.allow_methods, [""])
                  allow_origin_regexes = try(cors_policy.value.allow_origin_regexes, [""])
                  allow_origins        = try(cors_policy.value.allow_origins, [""])
                  disabled             = try(cors_policy.value.disabled, false)
                  expose_headers       = try(cors_policy.value.expose_headers, [""])
                  max_age              = try(cors_policy.value.max_age, null)
                }
              }

              dynamic "fault_injection_policy" {
                for_each = length(try(route_action.value.fault_injection_policy, {})) > 0 ? [route_action.value.fault_injection_policy] : []

                content {
                  dynamic "abort" {
                    for_each = length(try(fault_injection_policy.value.abort, {})) > 0 ? [fault_injection_policy.value.abort] : []

                    content {
                      http_status = abort.value.http_status # Required, HTTP code to reject connection, value must be set by the user
                      percentage  = try(abort.value.percentage, null)
                    }
                  }

                  dynamic "delay" {
                    for_each = length(try(fault_injection_policy.value.delay, {})) > 0 ? [fault_injection_policy.value.delay] : []

                    content {
                      percentage = try(delay.value.percentage, null)

                      dynamic "fixed_delay" {
                        for_each = length(try(delay.value.fixed_delay, {})) > 0 ? [delay.value.fixed_delay] : []

                        content {
                          seconds = fixed_delay.value.seconds # Required, Span of time at a resolution of a second
                          nanos   = try(fixed_delay.value.nanos, )
                        }
                      }
                    }
                  }
                }
              }

              dynamic "request_mirror_policy" {
                for_each = length(try(route_action.value.request_mirror_policy, {})) > 0 ? [route_action.value.request_mirror_policy] : []

                content {
                  backend_service = [for s in local.backend_services_id : s if can(regex(".*${request_mirror_policy.value.backend_service}.*", s))][0]
                }
              }

              dynamic "retry_policy" {
                for_each = length(try(route_action.value.retry_policy, {})) > 0 ? [route_action.value.retry_policy] : []

                content {
                  num_retries      = retry_policy.value.num_retries # Required, Specifies the allowed number retries. This number must be > 0.
                  retry_conditions = try(retry_policy.value.retry_conditions, [""])

                  dynamic "per_try_timeout" {
                    for_each = length(try(retry_policy.value.per_try_timeout, {})) > 0 ? [retry_policy.value.per_try_timeout] : []

                    content {
                      seconds = per_try_timeout.value.seconds # Required, Span of time at a resolution of a second. Must be from 0 to 315,576,000,000 inclusive.
                      nanos   = try(per_try_timeout.value.nanos, null)
                    }
                  }
                }
              }

              dynamic "timeout" {
                for_each = length(try(route_action.value.timeout, {})) > 0 ? [route_action.value.timeout] : []

                content {
                  seconds = timeout.value.seconds # Requireddefault_global_backend, Span of time at a resolution of a second. Must be from 0 to 315,576,000,000 inclusive
                  nanos   = try(timeout.value.nanos, null)
                }
              }

              dynamic "url_rewrite" {
                for_each = length(try(route_action.value.url_rewrite, {})) > 0 ? [route_action.value.url_rewrite] : []

                content {
                  host_rewrite        = try(url_rewrite.value.host_rewrite, null)
                  path_prefix_rewrite = try(url_rewrite.value.path_prefix_rewrite, null)
                }
              }

              dynamic "weighted_backend_services" {
                for_each = try(route_action.value.weighted_backend_services, [])

                content {
                  backend_service = [for s in local.backend_services_id : s if can(regex(".*${weighted_backend_services.value.backend_service}.*", s))][0]
                  weight          = weighted_backend_services.value.weight # Required, Specifies the fraction of traffic sent to backendService, computed as weight / (sum of all weightedBackendService weights in routeAction). The value must be between 0 and 1000

                  dynamic "header_action" {
                    for_each = length(try(weighted_backend_services.value.header_action, {})) > 0 ? [weighted_backend_services.value.header_action] : []

                    content {
                      request_headers_to_remove  = try(header_action.value.request_headers_to_remove, null)
                      response_headers_to_remove = try(header_action.value.response_headers_to_remove, null)

                      dynamic "request_headers_to_add" {
                        for_each = length(try(header_action.value.request_headers_to_add, {})) > 0 ? [header_action.value.request_headers_to_add] : []

                        content {
                          header_name  = request_headers_to_add.value.header_name
                          header_value = request_headers_to_add.value.header_value
                          replace      = request_headers_to_add.value.replace
                        }
                      }

                      dynamic "response_headers_to_add" {
                        for_each = length(try(header_action.value.response_headers_to_add, {})) > 0 ? [header_action.value.response_headers_to_add] : []

                        content {
                          header_name  = response_headers_to_add.value.header_name
                          header_value = response_headers_to_add.value.header_value
                          replace      = response_headers_to_add.value.replace
                        }
                      }
                    }
                  }
                }
              }
            }
          }

          dynamic "url_redirect" {
            for_each = length(try(path_rule.value.url_redirect, {})) > 0 ? [path_rule.value.url_redirect] : []

            content {
              host_redirect          = try(url_redirect.value.host_redirect, null)
              https_redirect         = try(url_redirect.value.https_redirect, null)
              path_redirect          = try(url_redirect.value.path_redirect, null)
              prefix_redirect        = try(url_redirect.value.path_redirect, null)
              redirect_response_code = try(url_redirect.value.redirect_response_code, 301)
              strip_query            = try(url_redirect.value.strip_query, false)
            }
          }
        }
      }

      dynamic "route_rules" {
        for_each = try(path_matcher.value.route_rules, [])

        content {
          priority = route_rules.value.priority
          service  = [for s in local.backend_services_id : s if can(regex(".*${path_rule.value.service}.*", s))][0]

          dynamic "header_action" {
            for_each = length(try(route_rules.value.header_action, {})) > 0 ? [route_rules.value.header_action] : []

            content {
              request_headers_to_remove  = header_action.value.request_headers_to_remove
              response_headers_to_remove = header_action.value.response_headers_to_remove

              dynamic "request_headers_to_add" {
                for_each = try(header_action.value.request_headers_to_add, [])

                content {
                  header_name  = request_headers_to_add.value.header_name
                  header_value = request_headers_to_add.value.header_value
                  replace      = request_headers_to_add.value.replace
                }
              }

              dynamic "response_headers_to_add" {
                for_each = try(header_action.value.response_headers_to_add, [])

                content {
                  header_name  = response_headers_to_add.value.header_name
                  header_value = response_headers_to_add.value.header_value
                  replace      = response_headers_to_add.value.replace
                }
              }
            }
          }

          dynamic "match_rules" {
            for_each = try(route_rules.value.match_rules, [])

            content {
              full_path_match     = try(match_rules.value.full_path_match, "")
              ignore_case         = try(match_rules.value.ignore_case, false)
              prefix_match        = try(match_rules.value.prefix_match, null)
              regex_match         = try(match_rules.value.regex_match, null)
              path_template_match = try(match_rules.value.path_template_match, null)

              dynamic "header_matches" {
                for_each = try(match_rules.value.match_rules, [])

                content {
                  exact_match   = try(header_matches.value.exact_match, null)
                  header_name   = try(header_matches.value.header_name, null)
                  invert_match  = try(header_matches.value.invert_match, null)
                  prefix_match  = try(header_matches.value.prefix_match, null)
                  present_match = try(header_matches.value.present_match, null)
                  regex_match   = try(header_matches.value.regex_match, null)
                  suffix_match  = try(header_matches.value.suffix_match, null)

                  dynamic "range_match" {
                    for_each = length(try(header_matches.value.exact_match, {})) > 0 ? [header_matches.value.exact_match] : []

                    content {
                      range_end   = range_match.value.range_end
                      range_start = range_match.value.range_start
                    }
                  }
                }
              }

              dynamic "metadata_filters" {
                for_each = try(match_rules.value.metadata_filters, {})

                content {
                  filter_match_criteria = metadata_filters.value.filter_match_criteria

                  dynamic "filter_labels" {
                    for_each = try(match_rules.value.filter_labels, {})

                    content {
                      name  = filter_labels.value.name
                      value = filter_labels.value.value
                    }
                  }
                }
              }

              dynamic "query_parameter_matches" {
                for_each = try(match_rules.value.query_parameter_matches, {})

                content {
                  exact_match   = try(query_parameter_matches.value.exact_match, null)
                  name          = query_parameter_matches.value.name
                  present_match = try(query_parameter_matches.value.present_match, null)
                  regex_match   = try(query_parameter_matches.value.regex_match, null)
                }
              }
            }
          }

          dynamic "route_action" {
            for_each = length(try(route_rules.value.route_action, {})) > 0 ? [route_rules.value.route_action] : []

            content {
              dynamic "timeout" {
                for_each = length(try(route_action.value.timeout, {})) > 0 ? [route_action.value.timeout] : []

                content {
                  seconds = timeout.value.seconds # Required
                  nanos   = try(timeout.value.nanos, null)
                }
              }

              dynamic "cors_policy" {
                for_each = length(try(route_action.value.cors_policy, {})) > 0 ? [route_action.value.cors_policy] : []

                content {
                  allow_credentials    = try(cors_policy.value.allow_credentials, null)
                  allow_headers        = try(cors_policy.value.allow_header, null)
                  allow_methods        = try(cors_policy.value.allow_methods, null)
                  allow_origin_regexes = try(cors_policy.value.allow_origin_regexes, null)
                  allow_origins        = try(cors_policy.value.allow_origins, null)
                  disabled             = try(cors_policy.value.disabled, null)
                  expose_headers       = try(cors_policy.value.expose_headers, null)
                  max_age              = try(cors_policy.value.max_age, null)
                }
              }

              dynamic "fault_injection_policy" {
                for_each = length(try(route_action.value.fault_injection_policy, {})) > 0 ? [route_action.value.fault_injection_policy] : []

                content {
                  dynamic "abort" {
                    for_each = length(try(fault_injection_policy.value.abort, {})) > 0 ? [fault_injection_policy.value.abort] : []

                    content {
                      http_status = try(abort.value.http_status, null)
                      percentage  = try(abort.value.percentage, null)
                    }
                  }

                  dynamic "delay" {
                    for_each = length(try(fault_injection_policy.value.delay, {})) > 0 ? [fault_injection_policy.value.delay] : []

                    content {
                      percentage = try(delay.value.percentage, null)

                      fixed_delay {
                        seconds = delay.value.seconds
                        nanos   = try(delay.value.nanos, null)
                      }
                    }
                  }
                }
              }

              dynamic "request_mirror_policy" {
                for_each = length(try(route_action.value.request_mirror_policy, {})) > 0 ? [route_action.value.request_mirror_policy] : []

                content {
                  backend_service = [for s in local.backend_services_id : s if can(regex(".*${request_mirror_policy.value.backend_service}.*", s))][0]
                }
              }

              dynamic "retry_policy" {
                for_each = length(try(route_action.value.request_mirror_policy, {})) > 0 ? [route_action.value.request_mirror_policy] : []

                content {
                  num_retries      = try(retry_policy.value.num_retries, null)
                  retry_conditions = try(retry_policy.value.retry_conditions, null)

                  dynamic "per_try_timeout" {
                    for_each = length(try(retry_policy.value.per_try_timeout, {})) > 0 ? [retry_policy.value.per_try_timeout] : []

                    content {
                      seconds = per_try_timeout.value.seconds
                      nanos   = try(per_try_timeout.value.nanos, null)
                    }
                  }
                }
              }

              dynamic "weighted_backend_services" {
                for_each = try(route_action.value.weighted_backend_services, [])

                content {
                  backend_service = [for s in local.backend_services_id : s if can(regex(".*${path_rule.value.service}.*", s))][0]
                  weight          = weighted_backend_services.value.weight

                  dynamic "header_action" {
                    for_each = length(try(weighted_backend_services.value.header_action, {})) > 0 ? [weighted_backend_services.value.header_action] : []

                    content {
                      request_headers_to_remove  = try(header_action.value.request_headers_to_remove, null)
                      response_headers_to_remove = try(header_action.value.response_headers_to_remove, null)

                      dynamic "request_headers_to_add" {
                        for_each = try(header_action.value.request_headers_to_add, {})

                        content {
                          header_name  = request_headers_to_add.value.header_name
                          header_value = request_headers_to_add.value.header_value
                          replace      = request_headers_to_add.value.replace
                        }
                      }

                      dynamic "response_headers_to_add" {
                        for_each = try(header_action.value.response_headers_to_add, {})

                        content {
                          header_name  = response_headers_to_add.value.header_name
                          header_value = response_headers_to_add.value.header_value
                          replace      = response_headers_to_add.value.replace
                        }
                      }
                    }
                  }
                }
              }

              dynamic "url_rewrite" {
                for_each = length(try(route_action.value.url_rewrite, {})) > 0 ? [route_action.value.url_rewrite] : []

                content {
                  host_rewrite          = url_rewrite.value.host_rewrite
                  path_prefix_rewrite   = url_rewrite.value.path_prefix_rewrite
                  path_template_rewrite = url_rewrite.value.path_template_rewrite
                }
              }
            }
          }

          dynamic "url_redirect" {
            for_each = length(try(route_rules.value.url_redirect, {})) > 0 ? [route_rules.value.url_redirect] : []

            content {
              host_redirect          = try(url_redirect.value.host_redirect, null)
              https_redirect         = try(url_redirect.value.https_redirect, null)
              path_redirect          = try(url_redirect.value.path_redirect, null)
              prefix_redirect        = try(url_redirect.value.path_redirect, null)
              redirect_response_code = try(url_redirect.value.redirect_response_code, 301)
              strip_query            = try(url_redirect.value.strip_query, false)
            }
          }
        }
      }

      dynamic "default_url_redirect" {
        for_each = length(try(path_matcher.value.default_url_redirect, {})) > 0 ? [path_matcher.value.default_url_redirect] : []

        content {
          host_redirect          = try(url_redirect.value.host_redirect, null)
          https_redirect         = try(url_redirect.value.https_redirect, null)
          path_redirect          = try(url_redirect.value.path_redirect, null)
          prefix_redirect        = try(url_redirect.value.path_redirect, null)
          redirect_response_code = try(url_redirect.value.redirect_response_code, 301)
          strip_query            = try(url_redirect.value.strip_query, false)
        }
      }
    }
  }

  dynamic "default_url_redirect" {
    for_each = try(var.url_map.default_url_redirect, {}) != {} ? [true] : []

    content {
      host_redirect          = try(url_redirect.value.host_redirect, null)
      https_redirect         = try(url_redirect.value.https_redirect, null)
      path_redirect          = try(url_redirect.value.path_redirect, null)
      prefix_redirect        = try(url_redirect.value.path_redirect, null)
      redirect_response_code = try(url_redirect.value.redirect_response_code, 301)
      strip_query            = try(url_redirect.value.strip_query, false)
    }
  }

  dynamic "default_route_action" {
    for_each = try(var.url_map.route_action, {}) != {} ? [true] : []

    content {
      dynamic "timeout" {
        for_each = try(default_route_action.value.timeout, {}) != {} ? [true] : []

        content {
          seconds = timeout.value.seconds # Required
          nanos   = try(timeout.value.nanos, null)
        }
      }

      dynamic "cors_policy" {
        for_each = try(default_route_action.value.cors_policy, {}) != {} ? [true] : []

        content {
          allow_credentials    = try(cors_policy.value.allow_credentials, null)
          allow_headers        = try(cors_policy.value.allow_header, null)
          allow_methods        = try(cors_policy.value.allow_methods, null)
          allow_origin_regexes = try(cors_policy.value.allow_origin_regexes, null)
          allow_origins        = try(cors_policy.value.allow_origins, null)
          disabled             = try(cors_policy.value.disabled, null)
          expose_headers       = try(cors_policy.value.expose_headers, null)
          max_age              = try(cors_policy.value.max_age, null)
        }
      }

      dynamic "fault_injection_policy" {
        for_each = try(default_route_action.value.fault_injection_policy, {}) != {} ? [true] : []

        content {
          dynamic "abort" {
            for_each = try(fault_injection_policy.value.abort, {}) != {} ? [true] : []

            content {
              http_status = try(abort.value.http_status, null)
              percentage  = try(abort.value.percentage, null)
            }
          }

          dynamic "delay" {
            for_each = try(fault_injection_policy.value.delay, {}) != {} ? [true] : []

            content {
              percentage = try(delay.value.percentage, null)

              fixed_delay {
                seconds = delay.value.seconds
                nanos   = try(delay.value.nanos, null)
              }
            }
          }
        }
      }

      dynamic "request_mirror_policy" {
        for_each = try(default_route_action.value.request_mirror_policy, {}) != {} ? [true] : []

        content {
          backend_service = [for s in local.backend_services_id : s if can(regex(".*${request_mirror_policy.value.backend_service}.*", s))][0]
        }
      }

      dynamic "retry_policy" {
        for_each = try(default_route_action.value.request_mirror_policy, {}) != {} ? [true] : []

        content {
          num_retries      = try(retry_policy.value.num_retries, null)
          retry_conditions = try(retry_policy.value.retry_conditions, null)

          dynamic "per_try_timeout" {
            for_each = try(retry_policy.value.per_try_timeout, {}) != {} ? [true] : []

            content {
              seconds = per_try_timeout.value.seconds
              nanos   = try(per_try_timeout.value.nanos, null)
            }
          }
        }
      }

      dynamic "weighted_backend_services" {
        for_each = default_route_action.value.weighted_backend_services

        content {
          backend_service = [for s in local.backend_services_id : s if can(regex(".*${path_rule.value.service}.*", s))][0]
          weight          = weighted_backend_services.value.weight

          dynamic "header_action" {
            for_each = try(weighted_backend_services.value.header_action, {}) != {} ? [true] : []

            content {
              request_headers_to_remove  = try(header_action.value.request_headers_to_remove, null)
              response_headers_to_remove = try(header_action.value.response_headers_to_remove, null)

              dynamic "request_headers_to_add" {
                for_each = try(header_action.value.request_headers_to_add, {}) != {} ? [true] : []

                content {
                  header_name  = request_headers_to_add.value.header_name
                  header_value = request_headers_to_add.value.header_value
                  replace      = request_headers_to_add.value.replace
                }
              }

              dynamic "response_headers_to_add" {
                for_each = try(header_action.value.response_headers_to_add, {}) != {} ? [true] : []

                content {
                  header_name  = response_headers_to_add.value.header_name
                  header_value = response_headers_to_add.value.header_value
                  replace      = response_headers_to_add.value.replace
                }
              }
            }
          }
        }
      }

      dynamic "url_rewrite" {
        for_each = default_route_action.value.url_rewrite

        content {
          host_rewrite        = url_rewrite.value.host_rewrite
          path_prefix_rewrite = url_rewrite.value.path_prefix_rewrite
        }
      }
    }
  }
}

resource "google_compute_region_target_https_proxy" "default" {
  count = local.target_proxy_type == "region_https" ? 1 : 0

  project     = var.project
  name        = "${local.name}-https-proxy"
  region      = var.region
  description = "${title(replace(var.name, "-", " "))} ${contains(["EXTERNAL", "EXTERNAL_CLASSIC"], upper(var.facing)) ? "External" : "Internal"} HTTPS Load Balancer Proxy"
  url_map     = google_compute_region_url_map.default[0].self_link

  ssl_certificates = var.ssl_certificates
  ssl_policy       = local.create_ssl_policy ? module.default_ssl_policy[0].self_link : var.ssl_policy
}

resource "google_compute_region_target_http_proxy" "default" {
  count = local.target_proxy_type == "region_http" ? 1 : 0

  project     = var.project
  name        = "${local.name}-http-proxy"
  region      = var.region
  description = "${title(replace(var.name, "-", " "))} ${contains(["EXTERNAL", "EXTERNAL_CLASSIC"], upper(var.facing)) ? "External" : "Internal"} HTTP Load Balancer Proxy"
  url_map     = google_compute_region_url_map.default[0].self_link
}

resource "google_compute_forwarding_rule" "default" {
  count = !local.global ? 1 : 0

  project               = var.project
  name                  = "${local.name}-fwd-rule"
  description           = "${title(replace(var.name, "-", " "))} ${contains(["EXTERNAL", "EXTERNAL_CLASSIC"], upper(var.facing)) ? "External" : "Internal"} Load Balancer Fordwarding Rule"
  region                = var.region
  network               = var.network
  subnetwork            = local.subnetwork
  allow_global_access   = local.load_balancing_scheme == "INTERNAL_MANAGED" ? var.allow_global_access : null
  load_balancing_scheme = local.load_balancing_scheme
  ip_address            = local.lb_ip_address
  ip_protocol           = var.ip_protocol
  port_range            = length(var.port_range) > 0 ? var.port_range : null
  target                = local.target_proxy_id
  service_label         = var.service_label == "" ? null : var.service_label
  labels                = var.labels
}

####################################################################
##### Create HTTP Regional Load Balancer for https redirection #####
####################################################################
resource "google_compute_region_url_map" "redirect_http" {
  count = var.enable_https_redirect && !local.global ? 1 : 0

  project     = var.project
  region      = var.region
  name        = "${local.name}-http-redirector"
  description = "${title(replace(var.name, "-", " "))} ${contains(["EXTERNAL", "EXTERNAL_CLASSIC"], upper(var.facing)) ? "External" : "Internal"} Regional Load Balancer HTTPS Redirector"

  default_url_redirect {
    https_redirect         = true
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
    strip_query            = false
  }
}


resource "google_compute_region_target_http_proxy" "redirect_http" {
  count = var.enable_https_redirect && !local.global ? 1 : 0

  provider = google-beta

  project     = var.project
  name        = "${local.name}-http-redirect-proxy"
  region      = var.region
  description = "${title(replace(var.name, "-", " "))} ${contains(["EXTERNAL", "EXTERNAL_CLASSIC"], upper(var.facing)) ? "External" : "Internal"} HTTP Load Balancer Proxy"
  url_map     = google_compute_region_url_map.redirect_http[0].self_link
}

resource "google_compute_forwarding_rule" "redirect_http" {
  count = var.enable_https_redirect && !local.global ? 1 : 0

  project               = var.project
  name                  = "${local.name}-http-redirect-fwd-rule"
  description           = "${title(replace(var.name, "-", " "))} ${contains(["EXTERNAL", "EXTERNAL_CLASSIC"], upper(var.facing)) ? "External" : "Internal"} Load Balancer Fordwarding Rule"
  region                = var.region
  network               = var.network
  subnetwork            = local.subnetwork
  allow_global_access   = local.load_balancing_scheme == "INTERNAL_MANAGED" ? var.allow_global_access : null
  load_balancing_scheme = local.load_balancing_scheme
  ip_address            = local.lb_ip_address # module.redirect_ip_address[0].id
  ip_protocol           = "TCP"
  port_range            = "80"
  target                = google_compute_region_target_http_proxy.redirect_http.0.id
  service_label         = var.service_label == "" ? null : var.service_label
  labels                = var.labels
}
