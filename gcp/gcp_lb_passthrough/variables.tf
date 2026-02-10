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

variable "region" {
  description = "Google Cloud Region"
  type        = string
  default     = "europe-west1"
}

variable "facing" {
  description = "Load Balancer facing. Values: EXTERNAL or INTERNAL"
  type        = string
  default     = "INTERNAL"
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

variable "network" {
  description = "VPC where the LB belongs"
  type        = string
}

variable "subnetwork" {
  description = "Subnetwork where the LB belongs"
  type        = string
}

variable "allow_global_access" {
  description = "Flag to allow global access if the LB is internal"
  type        = bool
  default     = true
}

variable "ip_protocol" {
  description = "Protocol to be use. Values: TCP, UDP, ESP, ICMP, L3_DEFAULT"
  type        = string
  default     = "TCP"
}

variable "ports" {
  description = "The ports, portRange, and allPorts fields are mutually exclusive. Only packets addressed to ports in the specified range will be forwarded to the backends configured with this forwarding rule."
  type        = list(string)
  default     = [""]
}

variable "backend_service" {
  description = "Backend definition"
  type = object({
    type                            = string # Values: INTERNET, SERVERLESS, INSTANCE_GROUP, PRIVATE_SERVICE_CONNECT,ZONAL_IP_PORT, NON_GCP_PRIVATE_IP_PORT 
    region                          = optional(string)
    connection_draining_timeout_sec = optional(number, 300)
    session_affinity                = optional(string, "NONE")
    timeout_sec                     = optional(number, 30)
    port                            = optional(number)
    destination_port                = optional(number)
    locality_lb_policy              = optional(string, "ROUND_ROBIN")

    backends     = optional(map(any), {})
    health_check = optional(any, {})

    cdn_policy       = optional(any, {})
    fail_over_policy = optional(any, {})
    iap              = optional(any, {})
    log_config       = optional(any, {})
  })
}

#######################################
# Optional resource variables section #
#######################################
variable "port_range" {
  description = "The ports, portRange, and allPorts fields are mutually exclusive. Only packets addressed to ports in the specified range will be forwarded to the backends configured with this forwarding rule."
  type        = string
  default     = ""
}

variable "all_ports" {
  description = "The ports, portRange, and allPorts fields are mutually exclusive. Only packets addressed to ports in the specified range will be forwarded to the backends configured with this forwarding rule."
  type        = bool
  default     = false
}

variable "is_mirroring_collector" {
  description = "Indicates whether or not this load balancer can be used as a collector for packet mirroring."
  type        = bool
  default     = false
}

variable "service_label" {
  description = "An optional prefix to the service name for this Forwarding Rule. If specified, will be the first label of the fully qualified service name"
  type        = string
  default     = null
}

variable "labels" {
  description = "Resource labels to represent user provided metadata."
  type        = map(string)
  default     = {}
}
