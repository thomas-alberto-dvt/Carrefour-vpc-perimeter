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
  description = "Name of the vpc network"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################
variable "description" {
  description = "A text description of the vpc network"
  type        = string
  default     = ""
}

variable "auto_create_subnetworks" {
  description = "When set to true, the network is created in 'auto subnet mode' and it will create a subnet for each region automatically across the 10.128.0.0/9 address range"
  type        = bool
  default     = false
}

variable "routing_mode" {
  description = "The network-wide routing mode to use, valid values are GLOBAL (default) and REGIONAL"
  type        = string
  default     = "GLOBAL"
}

variable "mtu" {
  description = "Maximum Transmission Unit in bytes, min 1300, max. 8896, default 1460"
  type        = number
  default     = 1460
}

variable "enable_ula_internal_ipv6" {
  description = "Enable ULA internal ipv6 on this network"
  type        = bool
  default     = false
}

variable "internal_ipv6_range" {
  description = "When enabling ula internal ipv6, caller optionally can specify the /48 range they want from the google defined ULA prefix fd20::/20"
  type        = string
  default     = ""
}

variable "network_firewall_policy_enforcement_order" {
  description = "Set the order that Firewall Rules and Firewall Policies are evaluated, valid values are BEFORE_CLASSIC_FIREWALL, AFTER_CLASSIC_FIREWALL (default)"
  type        = string
  default     = "AFTER_CLASSIC_FIREWALL"
}

variable "delete_default_routes_on_create" {
  description = "If set to true, default routes (0.0.0.0/0) will be deleted immediately after network creation"
  type        = bool
  default     = false
}
