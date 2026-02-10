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
  description = "IP Name"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "region" {
  description = "IP region"
  type        = string
  default     = "europe-west1"
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the created resources"
  type        = map(any)
  default     = {}
}

variable "global_ip" {
  description = "Set to true if you need a global IP address"
  type        = bool
  default     = false
}

variable "description" {
  description = "Description for the IP addres"
  type        = string
  default     = ""
}

variable "prefix_length" {
  description = "The prefix length of the IP range"
  type        = number
  default     = -1
}

variable "address" {
  description = "The desired IP address. Use not recommended"
  type        = string
  default     = ""
}

variable "address_type" {
  description = "The type of the address to reserve. allowed values INTERNAL or EXTERNAL"
  type        = string
  default     = "EXTERNAL"
}

variable "purpose" {
  description = "The purpose of the resource. allowed values VPC_PEERING, PRIVATE_SERVICE_CONNECT, only for regional: GCE_ENDPOINT, SHARED_LOADBALANCER_VIP, IPSEC_INTERCONNECT"
  type        = string
  default     = ""
}

variable "network_tier" {
  description = "The networking tier used for configuring this address. Allowed values: PREMIUM or STANDARD"
  type        = string
  default     = "PREMIUM"
}

variable "network" {
  description = "The URL of the network in which to reserve the address"
  type        = string
  default     = ""
}

variable "subnetwork" {
  description = "The URL of the subnetwork in which to reserve the address. Only for regional IP"
  type        = string
  default     = ""
}

variable "ipv6" {
  description = "Set to true if an IPV6 IP is required"
  type        = bool
  default     = false
}
