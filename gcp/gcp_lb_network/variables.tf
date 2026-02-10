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
  description = "Load Balancer facing. Values: EXTERNAL, EXTERNAL_MANAGED or INTERNAL_MANAGED"
  type        = string
  default     = "INTERNAL"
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

variable "ip_protocol" {
  description = "Protocol to be use. Value: TCP, SSL"
  type        = string
  default     = "TCP"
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
    port_name                       = optional(string, "https")
    destination_port                = optional(number)
    locality_lb_policy              = optional(string, "ROUND_ROBIN")

    backends     = optional(map(any))
    health_check = optional(any, { type = "tcp" })

    circuit_breakers = optional(any, {})
    cdn_policy       = optional(any, {})
    failover_policy  = optional(any, {})
    iap              = optional(any, {})
    log_config       = optional(any, {})
  })
}

#######################################
# Optional resource variables section #
#######################################
variable "regional" {
  description = "Boolean to set the LB Global/Cross-regional or regional"
  type        = bool
  default     = true
}

variable "target_proxy_config" {
  description = "Map for config the Target Proxy"
  type        = any
  default     = {}
  #{
  #  description = string # Default: ""
  #  proxy_header = string # Default: NONE. Values: NONE, PROXY_V1
  #  proxy_bind = bool # Default: false. This field only applies when the forwarding rule that references this target proxy has a loadBalancingScheme set to INTERNAL_SELF_MANAGED.
  #}
}

variable "port_range" {
  description = "The ports, portRange, and allPorts fields are mutually exclusive. Only packets addressed to ports in the specified range will be forwarded to the backends configured with this forwarding rule."
  type        = string
  default     = ""
}

variable "ports" {
  description = "List of up to 5 ports to be allowed in the load balancer"
  type        = list(string)
  default     = []
}

variable "all_ports" {
  description = "Set to true to allow all ports in the load balancer."
  type        = bool
  default     = false
}
variable "ip_version" {
  description = "Set the IP version for the forwarding rule"
  type        = string
  default     = "IPV4"
}

variable "source_ip_ranges" {
  description = "If not empty, this Forwarding Rule will only forward the traffic when the source IP address matches one of the IP addresses or CIDR ranges set here"
  type        = list(string)
  default     = [""]
}

variable "service_directory_registrations" {
  description = "Service Directory resources to register this forwarding rule with"
  type        = any
  default     = {}
  #object({
  #  namespace                = string
  #  service_directory_region = string
  #})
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
