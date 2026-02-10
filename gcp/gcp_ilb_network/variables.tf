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

# Zonal/Hybrid NEG
variable "neg_network" {
  description = "VPC's NEG name"
  type        = string
}

variable "endpoints" {
  description = "Map of network endpoints"
  type        = map(any)
}

variable "neg_port" {
  description = "Port NEG"
  type        = number
}

variable "neg_zone" {
  description = "NEG zone"
  type        = string
}

# IP port Forwarding Rule
variable "fwd_rule_port" {
  description = "Port to use in the forwarding rule"
  type        = number
}

variable "fwd_rule_network" {
  description = "VPC to use in the forwarding rule"
  type        = string
}

variable "fwd_rule_subnetwork" {
  description = "Subnetwork to use in the forwarding rule"
  type        = string
}

variable "fwd_rule_ip_address" {
  description = "Internal IP to use in the forwarding rule. Must be an IP existing in the Subnetwork CIDR"
  type        = string
}

# Proxy-only subnet
variable "create_proxy_only_subnet" {
  description = "Boolean to create or not the proxy-only subnetwork for envoys instances"
  type        = bool
}

#######################################
# Optional resource variables section #
#######################################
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

# Zonal/Hybrid NEG
variable "hybrid_neg" {
  description = "Boolean to set the NEG as Hybrid"
  type        = bool
  default     = false
}

variable "neg_subnetwork" {
  description = "Subnetwork's NEG name"
  type        = string
  default     = ""
}

# Backend configuration
variable "max_utilization" {
  description = "Maximum utilization backend rate"
  type        = number
  default     = 1.0
}

variable "max_connections" {
  description = "Maximum connections accedpted by a single backend definition"
  type        = number
  default     = 1024
}

variable "timeout_sec" {
  description = "value"
  type        = number
  default     = 30
}

#Proxy-only subnetwork to use by the envoys instances
variable "proxy_only_subnet_name" {
  description = "Proxy-Only subnet name"
  type        = string
  default     = ""
}

variable "proxy_only_subnet_cidr" {
  description = "CIDR for the proxy-only subnet"
  type        = string
  default     = ""
}

variable "global_acess" {
  description = "Allow global-access"
  type        = bool
  default     = true
}
