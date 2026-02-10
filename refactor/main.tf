locals {
  resources = [for p in var.project_numbers : "projects/${p}"]

  create_access_level = length(var.access_level_members) > 0 || length(var.access_level_ip_ranges) > 0

  access_levels = local.create_access_level ? [
    google_access_context_manager_access_level.default[0].name
  ] : []
}

# Access Level
resource "google_access_context_manager_access_level" "default" {
  count = local.create_access_level ? 1 : 0

  parent      = "accessPolicies/${var.access_policy_id}"
  name        = "accessPolicies/${var.access_policy_id}/accessLevels/${var.perimeter_name}_access_level"
  title       = "${var.perimeter_name}_access_level"
  description = var.access_level_description

  dynamic "basic" {
    for_each = var.access_level_custom_expression == "" ? [true] : []

    content {
      combining_function = var.access_level_combining_function

      conditions {
        members                = var.access_level_members
        ip_subnetworks         = var.access_level_ip_ranges
        regions                = var.access_level_regions
        required_access_levels = var.access_level_required_access_levels
        negate                 = var.access_level_negate

        dynamic "device_policy" {
          for_each = length(var.access_level_device_policy) > 0 ? [var.access_level_device_policy] : []

          content {
            require_screen_lock              = try(device_policy.value.require_screen_lock, false)
            allowed_encryption_statuses      = try(device_policy.value.allowed_encryption_statuses, [])
            allowed_device_management_levels = try(device_policy.value.allowed_device_management_levels, [])
            require_admin_approval           = try(device_policy.value.require_admin_approval, false)
            require_corp_owned               = try(device_policy.value.require_corp_owned, false)

            dynamic "os_constraints" {
              for_each = try(device_policy.value.os_constraints, [])

              content {
                os_type                    = os_constraints.value.os_type
                minimum_version            = try(os_constraints.value.minimum_version, "")
                require_verified_chrome_os = try(os_constraints.value.require_verified_chrome_os, false)
              }
            }
          }
        }

        dynamic "vpc_network_sources" {
          for_each = var.access_level_vpc_network_sources

          content {
            dynamic "vpc_subnetwork" {
              for_each = try(vpc_network_sources.value.vpc_subnetwork, null) != null ? [vpc_network_sources.value.vpc_subnetwork] : []

              content {
                network            = vpc_subnetwork.value.network
                vpc_ip_subnetworks = try(vpc_subnetwork.value.vpc_ip_subnetworks, [])
              }
            }
          }
        }
      }
    }
  }

  dynamic "custom" {
    for_each = var.access_level_custom_expression != "" ? [true] : []

    content {
      expr {
        expression  = var.access_level_custom_expression
        title       = var.access_level_custom_title
        description = var.access_level_custom_description
        location    = var.access_level_custom_location
      }
    }
  }
}

# Service Perimeter
resource "google_access_context_manager_service_perimeter" "default" {
  parent         = "accessPolicies/${var.access_policy_id}"
  name           = "accessPolicies/${var.access_policy_id}/servicePerimeters/${var.perimeter_name}"
  title          = var.perimeter_name
  description    = var.description
  perimeter_type = var.perimeter_type

  use_explicit_dry_run_spec = var.use_explicit_dry_run_spec

  # Enforced configuration
  dynamic "status" {
    for_each = var.use_explicit_dry_run_spec ? [] : [true]

    content {
      resources           = local.resources
      access_levels       = local.access_levels
      restricted_services = var.restricted_services

      dynamic "vpc_accessible_services" {
        for_each = var.enable_vpc_accessible_services ? [true] : []

        content {
          enable_restriction = true
          allowed_services   = var.vpc_accessible_services
        }
      }

      dynamic "ingress_policies" {
        for_each = var.ingress_policies

        content {
          title = try(ingress_policies.value.title, null)

          dynamic "ingress_from" {
            for_each = try(ingress_policies.value.from, null) != null ? [ingress_policies.value.from] : []

            content {
              identity_type = try(ingress_from.value.identity_type, null)
              identities    = try(ingress_from.value.identities, null)

              dynamic "sources" {
                for_each = try(ingress_from.value.sources, [])

                content {
                  resource     = try(sources.value.resource, null)
                  access_level = try(sources.value.access_level, null)
                }
              }
            }
          }

          dynamic "ingress_to" {
            for_each = try(ingress_policies.value.to, null) != null ? [ingress_policies.value.to] : []

            content {
              resources = try(ingress_to.value.resources, ["*"])
              roles     = try(ingress_to.value.roles, null)

              dynamic "operations" {
                for_each = try(ingress_to.value.operations, [])

                content {
                  service_name = try(operations.value.service_name, null)

                  dynamic "method_selectors" {
                    for_each = try(operations.value.method_selectors, [])

                    content {
                      method     = try(method_selectors.value.method, null)
                      permission = try(method_selectors.value.permission, null)
                    }
                  }
                }
              }
            }
          }
        }
      }

      dynamic "egress_policies" {
        for_each = var.egress_policies

        content {
          title = try(egress_policies.value.title, null)

          dynamic "egress_from" {
            for_each = try(egress_policies.value.from, null) != null ? [egress_policies.value.from] : []

            content {
              identity_type      = try(egress_from.value.identity_type, null)
              identities         = try(egress_from.value.identities, null)
              source_restriction = try(egress_from.value.source_restriction, null)

              dynamic "sources" {
                for_each = try(egress_from.value.sources, [])

                content {
                  access_level = try(sources.value.access_level, null)
                  resource     = try(sources.value.resource, null)
                }
              }
            }
          }

          dynamic "egress_to" {
            for_each = try(egress_policies.value.to, null) != null ? [egress_policies.value.to] : []

            content {
              resources          = try(egress_to.value.resources, ["*"])
              external_resources = try(egress_to.value.external_resources, [])
              roles              = try(egress_to.value.roles, null)

              dynamic "operations" {
                for_each = try(egress_to.value.operations, [])

                content {
                  service_name = try(operations.value.service_name, null)

                  dynamic "method_selectors" {
                    for_each = try(operations.value.method_selectors, [])

                    content {
                      method     = try(method_selectors.value.method, null)
                      permission = try(method_selectors.value.permission, null)
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  # Dry-run configuration
  dynamic "spec" {
    for_each = var.use_explicit_dry_run_spec ? [true] : []

    content {
      resources           = local.resources
      access_levels       = local.access_levels
      restricted_services = var.restricted_services

      dynamic "vpc_accessible_services" {
        for_each = var.enable_vpc_accessible_services ? [true] : []

        content {
          enable_restriction = true
          allowed_services   = var.vpc_accessible_services
        }
      }

      dynamic "ingress_policies" {
        for_each = var.ingress_policies

        content {
          title = try(ingress_policies.value.title, null)

          dynamic "ingress_from" {
            for_each = try(ingress_policies.value.from, null) != null ? [ingress_policies.value.from] : []

            content {
              identity_type = try(ingress_from.value.identity_type, null)
              identities    = try(ingress_from.value.identities, null)

              dynamic "sources" {
                for_each = try(ingress_from.value.sources, [])

                content {
                  resource     = try(sources.value.resource, null)
                  access_level = try(sources.value.access_level, null)
                }
              }
            }
          }

          dynamic "ingress_to" {
            for_each = try(ingress_policies.value.to, null) != null ? [ingress_policies.value.to] : []

            content {
              resources = try(ingress_to.value.resources, ["*"])
              roles     = try(ingress_to.value.roles, null)

              dynamic "operations" {
                for_each = try(ingress_to.value.operations, [])

                content {
                  service_name = try(operations.value.service_name, null)

                  dynamic "method_selectors" {
                    for_each = try(operations.value.method_selectors, [])

                    content {
                      method     = try(method_selectors.value.method, null)
                      permission = try(method_selectors.value.permission, null)
                    }
                  }
                }
              }
            }
          }
        }
      }

      dynamic "egress_policies" {
        for_each = var.egress_policies

        content {
          title = try(egress_policies.value.title, null)

          dynamic "egress_from" {
            for_each = try(egress_policies.value.from, null) != null ? [egress_policies.value.from] : []

            content {
              identity_type      = try(egress_from.value.identity_type, null)
              identities         = try(egress_from.value.identities, null)
              source_restriction = try(egress_from.value.source_restriction, null)

              dynamic "sources" {
                for_each = try(egress_from.value.sources, [])

                content {
                  access_level = try(sources.value.access_level, null)
                  resource     = try(sources.value.resource, null)
                }
              }
            }
          }

          dynamic "egress_to" {
            for_each = try(egress_policies.value.to, null) != null ? [egress_policies.value.to] : []

            content {
              resources          = try(egress_to.value.resources, ["*"])
              external_resources = try(egress_to.value.external_resources, [])
              roles              = try(egress_to.value.roles, null)

              dynamic "operations" {
                for_each = try(egress_to.value.operations, [])

                content {
                  service_name = try(operations.value.service_name, null)

                  dynamic "method_selectors" {
                    for_each = try(operations.value.method_selectors, [])

                    content {
                      method     = try(method_selectors.value.method, null)
                      permission = try(method_selectors.value.permission, null)
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    google_access_context_manager_access_level.default
  ]
}
