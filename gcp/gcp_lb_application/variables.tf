##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

####################################################################
#####          Environment Resource Variables Section          #####
####################################################################
variable "name" {
  description = "LB name"
  type        = string
}

variable "region" {
  description = "Google Cloud Region"
  type        = string
  default     = ""
}

variable "facing" {
  description = "Load Balancer facing. Values: EXTERNAL, EXTERNAL_MANAGED or INTERNAL_MANAGED"
  type        = string
  default     = "INTERNAL_MANAGED"
}

variable "global" {
  description = "Set the Application Load Balancer as global"
  type        = bool
  default     = false
}

variable "labels" {
  description = "Resource labels to represent user provided metadata."
  type        = map(string)
  default     = {}
}

####################################################################
#####                        IP address                        #####
####################################################################
variable "ip_address" {
  description = "Existing IP address. Required if 'create_address' is false"
  type        = string
  default     = ""
}

variable "ip_address_name" {
  description = "Existing IP address name. Required if 'create_address' is false"
  type        = string
  default     = ""
}

####################################################################
#####                     Backend Services                     #####
####################################################################
variable "default_service" {
  description = "Default backend service id to send unmatched requests"
  type        = string
  default     = ""
}

variable "default_url" {
  description = "Set the URL destination of unmatched requests to create a default service"
  type        = string
  default     = ""
}

variable "backend_services" {
  description = "Backends definition"
  type = map(object({
    type                            = string                # Values: INTERNET, SERVERLESS, INSTANCE_GROUP, PRIVATE_SERVICE_CONNECT,ZONAL_IP_PORT, NON_GCP_PRIVATE_IP_PORT 
    region                          = optional(string)      # required for SERVERLESS type
    global_backend                  = optional(bool, false) # only for PRIVATE_SERVICE_CONNECT and SERVERLESS types
    connection_draining_timeout_sec = optional(number, 300)
    session_affinity                = optional(string, "NONE")
    affinity_cookie_ttl_sec         = optional(number, 0)
    timeout_sec                     = optional(number, 30)
    protocol                        = optional(string)
    port                            = optional(number)
    port_name                       = optional(string, "https")
    destination_port                = optional(number)
    locality_lb_policy              = optional(string, "ROUND_ROBIN")
    security_policy                 = optional(string, "")
    custom_request_headers          = optional(list(string), [])
    custom_response_headers         = optional(list(string), [])

    backends     = optional(map(any))
    health_check = optional(any, { type = "http" })

    consistent_hash  = optional(any, {})
    circuit_breakers = optional(any, {})
    cdn_policy       = optional(any, {})
    fail_over_policy = optional(any, {})
    iap              = optional(any, {})
    log_config       = optional(any, {})
  }))
}

####################################################################
#####    SSL Managed Certificates & Certificate Manager Map    #####
####################################################################
variable "use_ssl_certificates" {
  description = "Set to true if you want to use classic ssl certificates instead of certificate manager certificates"
  type        = bool
  default     = false
}
variable "use_managed_certificates" {
  description = "Set to true if you want to automatically create google managed certificates to the domains used in the load balancer"
  type        = bool
  default     = false
}

variable "domains" {
  description = "List of domains you want to create certifcate for"
  type        = list(string)
  default     = [""]
}

variable "ssl_certificates" {
  description = "List of self links of existing managed or unmanaged ssl certificates to include in the load balancer"
  type        = list(string)
  default     = []
}

variable "certificates" {
  description = "Map of self links of existing managed or unmanaged certificate manager certificates to include in the load balancer. The key should be the host associated to the certificate."
  type        = map(string)
  default     = {}
}

variable "certificate_manager_tag" {
  description = "Tag for the naming of the certificate manager certificates. Max 15 charaters."
  type        = string
  default     = ""
}

variable "certificate_manager_map" {
  description = "A reference to the CertificateMap resource uri that identifies a certificate map associated with the given target proxy"
  type        = string
  default     = ""
}

####################################################################
#####                        SSL Policy                        #####
####################################################################
variable "ssl_policy" {
  description = "Existing SSL policy. If not provided, the module will create a new one"
  type        = string
  default     = ""
}

variable "ssl_policy_settings" {
  description = "Parameters for the new SSL policy"
  type = object({
    disable         = optional(bool, false)
    profile         = optional(string, "COMPATIBLE") # COMPATIBLE, MODERN, RESTRICTED
    min_tls_version = optional(string, "TLS_1_2")    # TLS_1_0, TLS_1_1, TLS_1_2
  })
}

####################################################################
#####                 Load Balancer Components                 #####
####################################################################
variable "network" {
  description = "VPC where the LB belongs"
  type        = string
}

variable "subnetwork" {
  description = "Subnetwork where the LB belongs"
  type        = string
  default     = ""
}

variable "enable_https_redirect" {
  description = "Enable HTTP to HTTPs redirection"
  type        = bool
  default     = false
}

variable "allow_global_access" {
  description = "Flag to allow global access if the LB is internal"
  type        = bool
  default     = true
}

variable "service_label" {
  description = "An optional prefix to the service name for this Forwarding Rule. If specified, will be the first label of the fully qualified service name"
  type        = string
  default     = ""
}

variable "ip_protocol" {
  description = "Protocol to be use in forwarding rule. Value: TCP, SSL"
  type        = string
  default     = "TCP"
}

variable "port_range" {
  description = "The ports, portRange, and allPorts fields are mutually exclusive. Only packets addressed to ports in the specified range will be forwarded to the backends configured with this forwarding rule."
  type        = string
  default     = ""
}

variable "target_protocol" {
  description = "Protocol to set in the target proxy"
  type        = string
  default     = "HTTP"
}

variable "url_map" {
  description = "Defined rules for the url map of the load balancer"
  type        = any
  default     = {}
  # type = object({
  #   host_rules = optional(list(object({
  #     domain       = string
  #     path_matcher = string
  #   })))

  #   path_matchers = optional(list(object({
  #     name            = string
  #     description     = optional(string)
  #     default_service = optional(string)
  #     path_rule = optional(map(object({
  #       paths   = list(string)
  #       service = string
  #       route_action = optional(object({
  #         cors_policy = optional(object({
  #           allow_credentials    = optional(bool, false)
  #           allow_header         = optional(list(string), [""])
  #           allow_methods        = optional(list(string), [""])
  #           allow_origin_regexes = optional(list(string), [""])
  #           allow_origins        = optional(list(string), [""])
  #           disabled             = optional(bool, false)
  #           expose_headers       = optional(list(string), [""])
  #           max_age              = optional(number)
  #         }))
  #         fault_injection_policy = optional(object({
  #           abort = object({
  #             http_status = string
  #             percentage  = string
  #           })
  #           delay = object({
  #             percentage = number
  #             fixed_delay = object({
  #               seconds = number
  #               nanos   = optional(number)
  #             })
  #           })
  #         }))
  #         request_mirror_policy = optional(object({
  #           backend_service = string
  #         }))
  #         retry_policy = optional(object({
  #           num_retries      = number
  #           retry_conditions = optional(list(string))
  #           per_retry_timeout = optional(object({
  #             seconds = number
  #             nanos   = optional(number)
  #           }))
  #         }))
  #         timeout = optional(object({
  #           seconds = number
  #           nanos   = optional(number)
  #         }))
  #         url_rewrite = optional(object({
  #           host_rewrite        = optional(string)
  #           path_prefix_rewrite = optional(string)
  #         }))
  #         weighted_backend_services = optional(list(object({
  #           backend_service = string
  #           weight          = number
  #           header_action = optional(object({
  #             request_headers_to_remove = optional(list(string))
  #             request_headers_to_add = optional(object({
  #               header_name  = string
  #               header_value = string
  #               reaplce      = bool
  #             }))
  #             response_headers_to_remove = optional(list(string))
  #             response_headers_to_add = optional(object({
  #               header_name  = string
  #               header_value = string
  #               reaplce      = bool
  #             }))
  #           }))
  #         })))
  #       }))
  #       url_redirect = optional(object({
  #         host_redirect          = optional(string)
  #         https_redirect         = optional(bool)
  #         path_redirect          = optional(string)
  #         prefix_redirect        = optional(string)
  #         redirect_response_code = optional(string)
  #         strip_query            = optional(bool)
  #       }))
  #     })))
  #   })))

  #   route_rules = optional(list(objct({
  #     priority = number
  #     service  = optional(string)
  #     header_action = optional(object({
  #       request_headers_to_remove = optional(list(string))
  #       request_headers_to_add = optional(object({
  #         header_name  = string
  #         header_value = string
  #         reaplce      = bool
  #       }))
  #       response_headers_to_remove = optional(list(string))
  #       response_headers_to_add = optional(object({
  #         header_name  = string
  #         header_value = string
  #         reaplce      = bool
  #       }))
  #     }))
  #     match_rules = optional(list(object({
  #       full_path_match     = string
  #       ignore_case         = bool
  #       prefix_match        = string
  #       regex_match         = string
  #       path_template_match = string
  #       header_matches = optional(list(object({
  #         exact_match   = optional(string)
  #         header_name   = optional(string)
  #         invert_match  = optional(string)
  #         prefix_match  = optional(string)
  #         present_match = optional(string)
  #         regex_match   = optional(string)
  #         suffix_match  = optional(string)
  #         range_match = optional(object({
  #           range_end   = number
  #           range_start = number
  #         }))
  #       })))
  #       metadata_filters = optinal(list(object({
  #         filter_match_criteria = string
  #         filter_labels = optional(list(object({
  #           name  = string
  #           value = string
  #         })))
  #       })))
  #       query_parameter_matches = optional(list(object({
  #         exact_match   = optional(number)
  #         name          = optional(number)
  #         present_match = optional(bool)
  #         regex_match   = optional(number)
  #       })))
  #     })))
  #     route_action = optional(object({
  #       timeout = optional(object({
  #         seconds = string
  #         nanos   = optional(number)
  #       }))
  #       cors_policy = optional(object({
  #         allow_credentials    = optional(bool, false)
  #         allow_header         = optional(list(string), [""])
  #         allow_methods        = optional(list(string), [""])
  #         allow_origin_regexes = optional(list(string), [""])
  #         allow_origins        = optional(list(string), [""])
  #         disabled             = optional(bool, false)
  #         expose_headers       = optional(list(string), [""])
  #         max_age              = optional(number)
  #       }))
  #       fault_injection_policy = optional(object({
  #         abort = object({
  #           http_status = string
  #           percentage  = string
  #         })
  #         delay = object({
  #           percentage = number
  #           fixed_delay = object({
  #             seconds = number
  #             nanos   = optional(number)
  #           })
  #         })
  #       }))
  #       request_mirror_policy = optional(object({
  #         backend_service = string
  #       }))
  #       retry_policy = optional(object({
  #         num_retries      = number
  #         retry_conditions = optional(list(string))
  #         per_retry_timeout = optional(object({
  #           seconds = number
  #           nanos   = optional(number)
  #         }))
  #       }))
  #       weighted_backend_services = optional(list(object({
  #         backend_service = string
  #         weight          = number
  #         header_action = optional(object({
  #           request_headers_to_remove = optional(list(string))
  #           request_headers_to_add = optional(object({
  #             header_name  = string
  #             header_value = string
  #             reaplce      = bool
  #           }))
  #           response_headers_to_remove = optional(list(string))
  #           response_headers_to_add = optional(object({
  #             header_name  = string
  #             header_value = string
  #             reaplce      = bool
  #           }))
  #         }))
  #       })))
  #       url_rewrite = optional(object({
  #         host_rewrite          = optional(string)
  #         path_prefix_rewrite   = optional(string)
  #         path_template_rewrite = optional(string)
  #       }))
  #     }))
  #     url_redirect = optional(object({
  #       host_redirect          = optional(string)
  #       https_redirect         = optional(bool)
  #       path_redirect          = optional(string)
  #       prefix_redirect        = optional(string)
  #       redirect_response_code = optional(string)
  #       strip_query            = optional(bool)
  #     }))
  #   })))

  #   default_url_redirect = optional(object({
  #     host_redirect          = optional(string)
  #     https_redirect         = optional(bool)
  #     path_redirect          = optional(string)
  #     prefix_redirect        = optional(string)
  #     redirect_response_code = optional(string)
  #     strip_query            = optional(bool)
  #   }))
  # })
}
