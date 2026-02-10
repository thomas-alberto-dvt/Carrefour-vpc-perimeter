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
  description = "Forwarding rule (PSC) name."
  type        = string
}

variable "target" {
  description = "Valid values: 'vpc-sc', 'all-apis', '<SERVICE-ATTACHMENT>'. For Private Service Connect forwarding rules that forward traffic to managed services, the target must be a service attachment."
  type        = string
}

variable "network" {
  description = "Name of the VPC where the Forwarding Rule/PSC will be deployed"
  type        = string
}

variable "subnetwork" {
  description = "Name of the subnetwork where the Forwarding Rule/PSC will be deployed"
  type        = string
}

variable "create_address" {
  description = "Bool to determine it creates or not the IP address associated to the PSC"
  type        = bool
  default     = true
}

#######################################
# Optional resource variables section #
#######################################

variable "global_access" {
  description = "Boolean tu allow (true) or deny (false) global acess for the forwarding rule"
  type        = bool
  default     = true
}

variable "ip_address" {
  description = "If create_address is false you MUST specify the IP resource which be attach to the PSC"
  type        = string
  default     = ""
}



