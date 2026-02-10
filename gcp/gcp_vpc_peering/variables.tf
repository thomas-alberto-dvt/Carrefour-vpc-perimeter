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
  description = "The name of the peering"
  type        = string
}

variable "network" {
  description = "Name, ID or selflink of the primary network of the peering"
  type        = string
}

variable "peer_network" {
  description = "ID or Selflink of the network to attach the firewall rule to"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################
variable "import_custom_routes" {
  description = "Whether to import the custom routes from the peer network"
  type        = bool
  default     = false
}

variable "import_subnet_routes_with_public_ip" {
  description = "Whether subnet routes with public IP range are imported"
  type        = bool
  default     = false
}

variable "export_custom_routes" {
  description = "Whether to export the custom routes to the peer network"
  type        = bool
  default     = false
}

variable "export_subnet_routes_with_public_ip" {
  description = "Whether subnet routes with public IP range are exported"
  type        = bool
  default     = true
}
