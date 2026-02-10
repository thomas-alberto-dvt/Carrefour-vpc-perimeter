##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

#######################################
# Required resource variables section #
#######################################
variable "name" {
  description = "Cloud Router name"
  type        = string
}

variable "network" {
  description = "Reference to the VPC where the Cloud router belongs"
  type        = string
}

variable "bgp" {
  description = "A text description of this resoure"
  type        = any

  # object {
  #  asn               = number, #REQUIRED
  #  advertise_mode    = string, # Optional, valid values DEFAULT and CUSTOM
  #  advertised_groups = list,   # Optional, list of advertised groups, [ALL_SUBNETS] is the unique enum value valid
  #  advertised_ip_ranges = , [  # Optional if advertised MODE is CUSTOM
  #    {
  #      range       = string
  #      description = string
  #    }
  #  ]
  #  keepalive_interval = number # Optional, Default: 20
  #  #BETA identifier_range   = string #  Optional, It is provided as a link-local IPv4 range (from 169.254.0.0/16), of size at least /30.  must not overlap with any IPv4 BGP session ranges
  #}
}

#######################################
# Optional resource variables section #
#######################################
variable "description" {
  description = "A text description of this resoure"
  type        = string
  default     = ""
}

variable "encrypted_interconnect_router" {
  description = " Indicates if a router is dedicated for use with encrypted VLAN attachments (interconnectAttachments)"
  type        = bool
  default     = false
}
