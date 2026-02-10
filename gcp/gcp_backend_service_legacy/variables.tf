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
  description = "Type of backend to create, SERVERLESS, INTERNET or GCE"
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

# GCE type required variables
variable "network" {
  description = "The network to which all network endpoints in the NEG belong"
  type        = string
  default     = ""
}

variable "instance" {
  description = "The name for a specific VM instance that the IP address belongs to"
  type        = string
  default     = ""
}

variable "instance_ip" {
  description = "IPv4 address of network endpoint"
  type        = string
  default     = ""
}

#######################################
# Optional resource variables section #
#######################################

variable "port" {
  description = "Port number of network endpoint"
  type        = number
  default     = 443
}

variable "port_name" {
  description = "Name of backend port"
  type        = string
  default     = "https"
}

variable "protocol" {
  description = "The protocol this BackendService uses to communicate with backends"
  type        = string
  default     = "HTTPS"
}

variable "load_balancing_scheme" {
  description = "Indicates whether the backend service will be used with internal or external load balancing, Possible values are EXTERNAL, INTERNAL_SELF_MANAGED, and EXTERNAL_MANAGED"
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

variable "session_affinity" {
  description = "Type of session affinity to use"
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

# Serverless type optional variables
variable "serverless_type" {
  description = "Set the type of serverless service to use, cloudrun or function"
  type        = string
  default     = ""
}

variable "service_name" {
  description = "Serverles service id (Cloud Run or Cloud Function)"
  type        = string
  default     = ""
}

# GCE type optional variables
variable "subnetwork" {
  description = "Optional subnetwork to which all network endpoints in the NEG belong"
  type        = string
  default     = ""
}

variable "zone" {
  description = "Zone where the network endpoint group is located"
  type        = string
  default     = ""
}
