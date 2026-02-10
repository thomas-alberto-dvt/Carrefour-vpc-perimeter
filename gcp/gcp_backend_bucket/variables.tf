##########################################
# Required environment variables section #
##########################################

variable "project" {
  description = "GCP project name"
  type        = string
}

#######################################
# Required resource variables section #
#######################################

variable "name" {
  description = "Name of the resource"
  type        = string
}

variable "bucket_name" {
  description = "Bucket name to include in the backend"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "custom_response_headers" {
  description = "Headers that the HTTP/S load balancer should add to proxied responses"
  type        = list(any)
  default     = []
}

variable "edge_security_policy" {
  description = "The security policy associated with this backend bucket"
  type        = string
  default     = ""
}

variable "compression_mode" {
  description = "Compress text responses using Brotli or gzip compression, based on the client's Accept-Encoding header. Valid values are: AUTOMATIC, DISABLED"
  type        = string
  default     = "DISABLEd"
}

variable "enable_cdn" {
  description = "Set to true to enable de CDN for the backend bucket"
  type        = bool
  default     = false
}

variable "cdn_policy" {
  description = "CDN configuration for the backend bucket"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   cache_key_policy = object({  # default {}
  #     query_string_whitelist = list(string)  # default []
  #     include_http_headers   = list(string)  # default []
  #   })
  #   signed_url_cache_max_age_sec = number  # default null
  #   default_ttl                  = number  # default null
  #   max_ttl                      = number  # default null
  #   client_ttl                   = number  # default null
  #   cache_mode                   = string  # default null
  #   serve_while_stale            = number  # default null
  #   request_coalescing           = bool    # default null
  #   negative_caching             = bool    # default null
  #   negative_caching_policy = list(object({  # default {}
  #     code = number  # default null
  #     ttl  = number  # default null
  #   }))
  #   bypass_cache_on_request_headers = list(string) # default [], max 5 elements
  # })
}
