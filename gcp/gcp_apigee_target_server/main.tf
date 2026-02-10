resource "google_apigee_target_server" "default" {
  env_id      = var.env_id
  name        = var.name
  description = var.description
  protocol    = var.protocol
  host        = var.host
  port        = var.port
  is_enabled  = var.is_enabled

  dynamic "s_sl_info" {
    for_each = length(var.s_sl_info) > 0 && try(var.s_sl_info.enabled, false) ? [true] : []

    content {
      enabled                  = try(var.s_sl_info.enabled, false)
      client_auth_enabled      = try(var.s_sl_info.client_auth_enabled, false)
      key_store                = try(var.s_sl_info.key_store, null)
      key_alias                = try(var.s_sl_info.key_alias, null)
      trust_store              = try(var.s_sl_info.trust_store, null)
      ignore_validation_errors = try(var.s_sl_info.ignore_validation_errors, null)
      protocols                = try(var.s_sl_info.protocols, [])
      ciphers                  = try(var.s_sl_info.ciphers, [])

      dynamic "common_name" {
        for_each = length(coalesce(var.s_sl_info.common_name, {})) > 0 ? [true] : []

        content {
          value          = try(var.s_sl_info.common_name.value, null)
          wildcard_match = try(var.s_sl_info.common_name.wildcard_match, null)
        }
      }
    }
  }
}
