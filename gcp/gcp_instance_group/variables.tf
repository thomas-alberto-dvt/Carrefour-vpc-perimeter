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
  description = "MIG name"
  type        = string
}

variable "zone" {
  description = "Google Cloud Zone"
  type        = string
}

variable "instances" {
  description = "List of the instances, in self link format or single name"
  type        = list(string)
}

#######################################
# Optional resource variables section #
#######################################
variable "network" {
  description = "Network where the instances belongs"
  type        = string
  default     = ""
}

variable "description" {
  description = "MIG's description"
  type        = string
  default     = ""
}

variable "named_ports" {
  description = "Block of named_port configuration"
  type        = any
  default     = {}
  # {
  #   port = number # Required
  # }
}
