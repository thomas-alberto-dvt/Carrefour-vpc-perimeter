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

variable "type" {
  description = "Type of backend to create, PRIVATE_SERVICE_CONNECT, SERVERLESS, INTERNET, INSTANCE_GROUP, ZONAL_IP_PORT, NON_GCP_PRIVATE_IP_PORT"
  type        = string
}

# Internet type required variables
variable "domain" {
  description = "Fully qualified domain name of network endpoint or IPv4 address external endpoint"
  type        = string
  default     = ""
}

# Serverless type required variables
variable "region" {
  description = "A reference to the region where the Serverless NEGs Reside"
  type        = string
  default     = ""
}

variable "global_backend" {
  description = "Set the backend service as global"
  type        = bool
  default     = false
}

# GCE type required variables
variable "network" {
  description = "The network to which all network endpoints in the NEG belong"
  type        = string
  default     = ""
}

variable "health_check" {
  description = "Map for healthchek definition and configuration"
  type = object({
    type               = string # Required. Values: http, https or tcp
    check_interval_sec = optional(number, 5)
    description        = optional(string, "")
    healthy_threshold  = optional(number, 2)
    timeout_sec        = optional(number, 5)
    enable_log         = optional(bool, false)

    # For HTTPs, TCP and HTTP health check:  
    host               = optional(string, "")  # Only for HTTP(s)
    request_path       = optional(string, "/") # Only for HTTP(s)
    response           = optional(string)
    request            = optional(string) # Only for TCP
    port               = optional(number, 443)
    port_name          = optional(string, "")
    proxy_header       = optional(string, "NONE")
    port_specification = optional(string, "USE_FIXED_PORT")
  })
  validation {
    condition     = contains(["http", "https", "tcp"], var.health_check.type)
    error_message = "Health Check type must be: http, https or tcp"
  }
  default = {
    type = "https"
  }
}

#######################################
# Optional resource variables section #
#######################################
variable "description" {
  description = "Backend description"
  type        = string
  default     = ""
}

variable "port" {
  description = "Port number of network endpoint"
  type        = number
  default     = 443
}

variable "destination_port" {
  description = "Required only if type is 'GCE_VM_IP_PORTMAP'. Port number of destinantion port network endpoint"
  type        = number
  default     = 443
}

variable "port_name" {
  description = "Name of backend port. A named port on a backend instance group representing the port for communication to the backend VMs in that group. Required when the loadBalancingScheme is EXTERNAL, EXTERNAL_MANAGED, INTERNAL_MANAGED, or INTERNAL_SELF_MANAGED and the backends are instance groups. The named port must be defined on each backend instance group. This parameter has no meaning if the backends are NEGs. API sets a default of 'http' if not given. Must be omitted when the loadBalancingScheme is INTERNAL (Internal TCP/UDP Load Balancing)."
  type        = string
  default     = "https"
}

variable "protocol" {
  description = "The protocol this BackendService uses to communicate with backends"
  type        = string
  default     = "HTTPS"
}

variable "load_balancing_scheme" {
  description = "Indicates whether the backend service will be used with internal or external load balancing, Possible values are INTERNAL, EXTERNAL, INTERNAL_SELF_MANAGED, INTERNAL_MANAGED and EXTERNAL_MANAGED"
  type        = string
  default     = "EXTERNAL"
}

variable "enable_log" {
  description = "Whether to enable logging for the load balancer traffic served by this backend service"
  type        = bool
  default     = false
}

variable "sample_rate" {
  description = "This field can only be specified if logging is enabled for this backend service. The value of the field must be in [0, 1]"
  type        = number
  default     = 1.0
}

variable "consistent_hash" {
  description = "Consistent Hash-based load balancing can be used to provide soft session affinity based on HTTP headers, cookies or other properties"
  type        = any
  default     = {}
}

variable "enable_cdn" {
  description = "If true, enable Cloud CDN for this RegionBackendService."
  type        = bool
  default     = false
}

variable "locality_lb_policy" {
  description = "dicates what kind of load balancing this regional backend service will be used for."
  type        = string
  default     = "ROUND_ROBIN"
}

variable "session_affinity" {
  description = "Type of session affinity to use. Values: NONE, CLIENT_IP, CLIENT_IP_PORT_PROTO, CLIENT_IP_PROTO, GENERATED_COOKIE, HEADER_FIELD, HTTP_COOKIE, CLIENT_IP_NO_DESTINATION"
  type        = string
  default     = "NONE"
}

variable "affinity_cookie_ttl_sec" {
  description = "Lifetime of cookies in seconds if session_affinity is GENERATED_COOKIE"
  type        = string
  default     = 0
}

variable "connection_draining_timeout_sec" {
  description = "Time for which instance will be drained"
  type        = number
  default     = 300
}

variable "timeout_sec" {
  description = "How many seconds to wait for the backend before considering it a failed request"
  type        = number
  default     = 30
}

variable "custom_request_headers" {
  description = "Headers that the HTTP/S load balancer should add to proxied requests"
  type        = list(any)
  default     = []
}

variable "custom_response_headers" {
  description = "Headers that the HTTP/S load balancer should add to proxied responses"
  type        = list(any)
  default     = []
}

variable "security_policy" {
  description = "The security policy associated with this backend service"
  type        = string
  default     = ""
}

# GCE type optional variables
variable "subnetwork" {
  description = "Optional subnetwork to which all network endpoints in the NEG belong"
  type        = string
  default     = ""
}

variable "backends" {
  description = "Map to define the backend configuration"
  type = map(object({
    instance_group         = optional(string) # Required if var.type="INSTANCE_GROUP"
    balancing_mode         = optional(string, "")
    capacity_scaler        = optional(number, 1.0)
    description            = optional(string)
    failover               = optional(bool, false)
    port_name              = optional(string) # Required if var.facing="EXTERNAL"
    zone                   = optional(string) # Required if var.type="ZONAL"
    psc_target_service     = optional(string)
    external_endpoint_port = optional(string) # Required for INTERNET backends
    domain                 = optional(string) # Required for INTERNET backends

    max_connections              = optional(number, 0)
    max_connections_per_instance = optional(number, 0)
    max_connections_per_endpoint = optional(number, 0)
    max_rate                     = optional(number, 0)
    max_rate_per_instance        = optional(number, 0)
    max_rate_per_endpoint        = optional(number, 0)
    max_utilization              = optional(number, 0)

    network_endpoints = optional(
      list(object({
        instance   = optional(string)
        ip_address = string
        port       = number
    })), [])

    cloud_run = optional(object({
      service_name = string
      tag          = optional(string)
      url_mask     = optional(string)
    }))

    cloud_function = optional(object({
      function_name = string
      url_mask      = optional(string)
    }))
  }))
}

variable "circuit_breakers" {
  description = "Map to define circuit_breakers block"
  type        = any
  default     = {}
  #{
  #  max_requests_per_connection = number # Default: 10000
  #  max_connections = number # Default: 1024
  #  max_pending_requests = number # Default: 1024
  #  max_requests = number # Default: 1024
  #  max_retries = number # Default: 3
  #}
}

variable "cdn_policy" {
  description = "Map to define the CDN policy"
  type        = any
  default     = {}
  #{
  #  signed_url_cache_max_age_sec = number # Default: 3600
  #  default_ttl = number # Default: null
  #  max_ttl = number # Default: null
  #  client_ttl = number # Default: null
  #  negative_caching = bool # Default: false
  #  cache_mode = string # Default: null. Values: USE_ORIGIN_HEADERS, FORCE_CACHE_ALL, CACHE_ALL_STATIC
  #  server_while_stale = bool # Default: false
  #  cache_key_policy = {
  #    include_host = bool # Default: false
  #    include_protocol = bool # Default: false
  #    include_query_string = bool # Default: false
  #    query_string_blacklist = string  # Default: ""
  #    query_string_whitelist = string # Default: ""
  #    include_named_cookies = bool # Default: false
  #  }
  #  negative_caching_policy = {
  #    code = number # Default: 404
  #  }
  #}
}

variable "failover_policy" {
  description = "Map to defie the failover policy"
  type        = any
  default     = {}
  #{
  #  disable_connection_drain_on_failover = bool # Default: false
  #  drop_traffic_if_unhealthy = bool # Default: false
  #  failover_ratio = number # Default: null
  #}
}

variable "iap" {
  description = "Map to define IAP options"
  type        = any
  default     = {}
  # {
  #   enabled              = bool   # required, default false
  #   oauth2_client_id     = string # required: OAuth2 Client ID for IAP
  #   oauth2_client_secret = string # required: OAuth2 Client Secret (Sensitive)
  # }
}

variable "log_config" {
  description = "Map to define logging configuration"
  type        = any
  default     = {}
  #{
  #  enable = bool # Default: false
  #  sample_rate = number # Default: 1.0, value must be in [0, 1]
  #}
}
