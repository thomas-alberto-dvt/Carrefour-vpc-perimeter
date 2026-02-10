resource "google_compute_security_policy" "default" {
  project     = var.project
  name        = var.name
  description = var.description
  type        = var.type

  dynamic "advanced_options_config" {
    for_each = try(var.advanced_options_config.json_parsing, "") == "STANDARD" && var.type == "CLOUD_ARMOR" ? [true] : []

    content {
      json_parsing = var.advanced_options_config.json_parsing
      log_level    = try(var.advanced_options_config.log_level, "NORMAL")

      dynamic "json_custom_config" {
        for_each = length(try(var.advanced_options_config.content_types, [])) != 0 ? [true] : []

        content {
          content_types = try(var.advanced_options_config.content_types, [])
        }
      }
    }
  }

  dynamic "adaptive_protection_config" {
    for_each = var.type == "CLOUD_ARMOR" ? [true] : []

    content {
      layer_7_ddos_defense_config {
        enable          = try(var.adaptive_protection_config.enable, false)
        rule_visibility = try(var.adaptive_protection_config.rule_visibility, null)
      }
    }
  }

  # Custom rules
  dynamic "rule" {
    for_each = var.rules

    content {
      description = try(rule.value.description, "Rule ${rule.value.priority}")
      action      = rule.value.action
      priority    = rule.value.priority
      preview     = try(rule.value.preview, false)

      match {
        versioned_expr = try(rule.value.expression, "") == "" ? "SRC_IPS_V1" : null

        dynamic "config" {
          for_each = try(rule.value.expression, "") == "" ? [true] : []

          content {
            src_ip_ranges = rule.value.ranges
          }
        }

        dynamic "expr" {
          for_each = try(rule.value.expression, "") != "" ? [true] : []

          content {
            expression = rule.value.expression
          }
        }
      }

      dynamic "rate_limit_options" {
        for_each = contains(["rate_based_ban", "throttle"], try(rule.value.action, "")) ? [true] : []

        content {
          ban_duration_sec    = rule.value.ban_duration_sec
          conform_action      = "allow"
          enforce_on_key      = try(rule.value.enforce_on_key, "ALL")
          enforce_on_key_name = contains(["HTTP_HEADER", "HTTP_COOKIE"], try(rule.value.enforce_on_key, null)) ? try(rule.value.enforce_on_key, null) : null
          exceed_action       = try(rule.value.exceed_action, "deny(404)")

          dynamic "ban_threshold" {
            for_each = "${try(rule.value.ban_threshold_count, "")}${try(rule.value.ban_threshold_interval, "")}" != "" ? [true] : []

            content {
              count        = try(rule.value.ban_threshold_count, null)
              interval_sec = try(rule.value.ban_threshold_interval, null)
            }

          }

          dynamic "rate_limit_threshold" {
            for_each = "${try(rule.value.rate_limit_threshold_count, "")}${try(rule.value.rate_limit_threshold_interval, "")}" != "" ? [true] : []

            content {
              count        = try(rule.value.rate_limit_threshold_count, null)
              interval_sec = try(rule.value.rate_limit_threshold_interval, null)
            }
          }
        }
      }

      dynamic "redirect_options" {
        for_each = try(rule.value.redirect_type, "") != "" ? [true] : []

        content {
          type   = rule.value.redirect_type
          target = try(rule.value.redirect_target, null)
        }
      }
    }
  }

  # Default rule
  rule {
    description = "default rule"
    action      = var.default_action
    priority    = "2147483647"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}
