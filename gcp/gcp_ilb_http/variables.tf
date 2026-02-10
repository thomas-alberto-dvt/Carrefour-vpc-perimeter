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

variable "network" {
  description = "The URL of the network in which to reserve the address. Required if 'create_address' is true"
  type        = string
  default     = ""
}

variable "subnetwork" {
  description = "The URL of the subnetwork in which to reserve the address. . Required if 'create_address' is true"
  type        = string
  default     = ""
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

variable "allow_global_access" {
  description = "If true, clients can access ILB from all regions"
  type        = bool
  default     = false
}

variable "ssl_certificates" {
  description = "List of self links of existing managed or unmanaged certificates to include in the load balancer"
  type        = list(string)
  default     = []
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

variable "default_service" {
  description = "Default backend service id to send unmatched requests"
  type        = string
  default     = ""
}

variable "https" {
  description = "Set to true for create a https load balancer"
  type        = bool
  default     = true
}

variable "url_map" {
  description = "Defined rules for the url map of the load balancer"
  type        = map(any)
  default     = {}

  # example of used fields

  # type = map(object({
  #   id           = string        # required
  #   name         = string        # required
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
  #   serverless_type                 = string       # required, valida values are run, function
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
