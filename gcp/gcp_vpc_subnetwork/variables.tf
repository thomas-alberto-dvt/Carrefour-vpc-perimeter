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
variable "ip_cidr_range" {
  description = "The range of internal addresses that are owned by this subnetwork"
  type        = string
}

variable "name" {
  description = "The name of the vpc subnetwork"
  type        = string
}

variable "network" {
  description = "The vpc network ID the subnetwork belongs to"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################
variable "region" {
  description = "The GCP region for this subnetwork"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description of the subnetwork"
  type        = string
  default     = ""
}

variable "purpose" {
  description = "The purpose of the resource, valid values are PRIVATE_RFC_1918 (default), REGIONAL_MANAGED_PROXY, GLOBAL_MANAGED_PROXY, or PRIVATE_SERVICE_CONNECT"
  type        = string
  default     = "PRIVATE"
}

variable "role" {
  description = "The role of subnetwork. Currently, this field is only used when purpose is REGIONAL_MANAGED_PROXY, valid values are ACTIVE (default) or BACKUP"
  type        = string
  default     = "ACTIVE"
}

variable "secondary_ip_range" {
  description = "An array of configurations for secondary IP ranges for VM instances contained in this subnetwork"
  type = list(object({
    name          = optional(string)
    ip_cidr_range = optional(string)
  }))
  default = null
}

variable "send_secondary_ip_range_if_empty" {
  description = "Controls the removal behavior of secondary_ip_range"
  type        = bool
  default     = false
}

variable "private_ip_google_access" {
  description = "When enabled, VMs in this subnetwork without external IP addresses can access Google APIs and services by using Private Google Access"
  type        = bool
  default     = true
}

variable "private_ipv6_google_access" {
  description = "The private IPv6 google access type for the VMs in this subnet"
  type        = string
  default     = ""
}

variable "log_config" {
  description = "value"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   aggregation_interval = string        # optional
  #   flow_sampling        = string        # optional
  #   metadata             = string        # optional, valid values are EXCLUDE_ALL_METADATA, INCLUDE_ALL_METADATA, CUSTOM_METADATA
  #   metadata_fields      = list(string)  # optional
  #   filter_expr          = string        # optional, Export filter used to define which VPC flow logs should be logged, as as CEL expression
  # })
}

variable "stack_type" {
  description = "The stack type for this subnet to identify whether the IPv6 feature is enabled or not, valid values are IPV4_ONLY or IPV4_IPV6"
  type        = string
  default     = "IPV4_ONLY"
}

variable "ipv6_access_type" {
  description = "The access type of IPv6 address this subnet holds, valid values are EXTERNAL or INTERNAL"
  type        = string
  default     = ""
}

variable "reserved_internal_range" {
  description = "The ID of the reserved internal range. Must be prefixed with 'networkconnectivity.googleapis.com' E.g. 'networkconnectivity.googleapis.com/projects/{project}/locations/global/internalRanges/{rangeId}'"
  type        = string
  default     = null
}
