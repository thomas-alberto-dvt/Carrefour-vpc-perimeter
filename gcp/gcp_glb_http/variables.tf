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
  description = "LB name"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "region" {
  description = "Google Cloud Region"
  type        = string
  default     = "europe-west1"
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the created resources"
  type        = map(any)
  default     = {}
}

variable "create_address" {
  description = "Set to false if you will provide an existing IP address"
  type        = bool
  default     = false
}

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

variable "use_ssl_certificates" {
  description = "Set to true if you want to use classic ssl certificates instead of certificate manager certificates"
  type        = bool
  default     = false
}

variable "use_managed_certificates" {
  description = "Set to true if you want to automatically create managed certificates to the domains used in the load balancer"
  type        = bool
  default     = false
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

variable "certificate_manager_map" {
  description = "A reference to the CertificateMap resource uri that identifies a certificate map associated with the given target proxy"
  type        = string
  default     = ""
}

variable "certificate_manager_tag" {
  description = "Tag for the naming of the certificate manager certificates. Max 15 charaters."
  type        = string
  default     = ""
}

variable "create_ssl_policy" {
  description = "Set to false if you will provide an existing SSL policy"
  type        = bool
  default     = true
}

variable "ssl_policy" {
  description = "Existing SSL policy. Required if 'create_ssl_policy' is false"
  type        = string
  default     = ""
}

variable "ssl_policy_settings" {
  description = "Parameters for the new SSL policy"
  type = object({
    min_tls_version = string # TLS_1_0, TLS_1_1, TLS_1_2
    profile         = string # COMPATIBLE, MODERN, RESTRICTED
    custom_features = list(string)
  })
  default = {
    min_tls_version = "TLS_1_2"
    profile         = "COMPATIBLE"
    custom_features = []
  }
}

variable "create_default_url" {
  description = "Set to true for create a default destination for requests that not math with any rule"
  type        = bool
  default     = true
}

variable "default_url" {
  description = "Default URL to send unmatched requests. Required if 'create_default_url' is true"
  type        = string
  default     = "carrefour.es"
}

variable "create_https_redirection" {
  description = "Set to true for create a https redirection for http requests"
  type        = bool
  default     = true
}

variable "security_policy" {
  description = "Security policy id or name; projects/{{project}}/global/securityPolicies/{{name}}"
  type        = string
  default     = ""
}

variable "url_map" {
  description = "Defined rules for the url map of the load balancer"
  type        = map(any)
  default     = {}

  # example of used fields

  # type = map(object({
  #   id           = string        # required
  #   name         = string        # required
  #   domain       = string        # required  
  #   path_matcher = string        # required
  #   path_rules   = list(string)  # optional
  # }))
}

variable "serverless_backends" {
  description = "List of objects that represents the serverless backend services for load balancers"
  type        = map(any)
  default     = {}

  # example of used fields

  # type = map(object({
  #   domain                          = string       # required
  #   service_name                    = string       # required
  #   serverless_type                 = string       # required, valid values are run, function
  #   region                          = string       # optional, default ""
  #   self_managed_certificate        = bool         # optional, default false
  #   path_rules                      = list(string) # optional
  #   affinity_cookie_ttl_sec         = number       # optional
  #   connection_draining_timeout_sec = number       # optional, default 300
  #   timeout_sec                     = number       # optional, default 30
  #   security_policy                 = string       # optional
  #   custom_request_headers          = list(string) # optional
  #   custom_response_headers         = list(string) # optional
  #   enable_log                      = bool         # optional, default true
  #   log_sample_rate                 = number       # optional, default 1.0
  # }))
}

variable "bucket_backends" {
  description = "List of objects that represents the bucket backend for load balancers"
  type        = map(any)
  default     = {}

  # example of used fields

  # type = map(object({
  #   domain                   = string       # required
  #   self_managed_certificate = bool         # optional, default false
  #   name                     = string       # required
  #   bucket_name              = string       # required
  #   compression_mode         = string       # optional, Valid values are: AUTOMATIC, DISABLED
  #   path_rules               = list(string) # optional
  #   custom_response_headers  = list(string) # optional
  #   edge_security_policy     = string       # optional, Security Policy associated
  # }))
}
