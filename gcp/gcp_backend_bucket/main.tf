locals {
  edge_security_policy_id = length(regexall("^projects/${var.project}/global/securityPolicies/.{1,}$", var.edge_security_policy)) > 0 ? var.edge_security_policy : "projects/${var.project}/global/securityPolicies/${var.edge_security_policy}"
  edge_security_policy    = var.edge_security_policy != "" ? local.edge_security_policy_id : null
}

resource "google_compute_backend_bucket" "default_backend" {
  project     = var.project
  name        = "${var.name}-bucket-backend"
  description = "${title(replace(var.name, "-", " "))} Bucket Backend"
  bucket_name = var.bucket_name

  custom_response_headers = var.custom_response_headers
  edge_security_policy    = local.edge_security_policy

  compression_mode = var.compression_mode
  enable_cdn       = var.enable_cdn

  dynamic "cdn_policy" {
    for_each = var.enable_cdn && length(var.cdn_policy) > 0 ? [true] : []

    content {
      dynamic "cache_key_policy" {
        for_each = length(try(var.cdn_policy.cache_key_policy, {})) > 0 ? [true] : []

        content {
          query_string_whitelist = try(var.cdn_policy.cache_key_policy.query_string_whitelist, [])
          include_http_headers   = try(var.cdn_policy.cache_key_policy.include_http_headers, [])
        }
      }

      signed_url_cache_max_age_sec = try(var.cdn_policy.signed_url_cache_max_age_sec, null)
      default_ttl                  = try(var.cdn_policy.default_ttl, null)
      max_ttl                      = try(var.cdn_policy.max_ttl, null)
      client_ttl                   = try(var.cdn_policy.client_ttl, null)

      cache_mode         = try(var.cdn_policy.cache_mode, null)
      serve_while_stale  = try(var.cdn_policy.serve_while_stale, null)
      request_coalescing = try(var.cdn_policy.request_coalescing, null)
      negative_caching   = try(var.cdn_policy.negative_caching, null)

      dynamic "negative_caching_policy" {
        for_each = try(var.cdn_policy.negative_caching_policy, [])

        content {
          code = try(negative_caching_policy.value.code, null)
          ttl  = try(negative_caching_policy.value.ttl, null)
        }
      }

      dynamic "bypass_cache_on_request_headers" {
        for_each = try(var.cdn_policy.bypass_cache_on_request_headers, [])

        content {
          header_name = bypass_cache_on_request_headers.value
        }
      }
    }
  }
}
