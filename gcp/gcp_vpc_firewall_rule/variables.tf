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
  description = "The name of the firewall rule"
  type        = string
}

variable "network" {
  description = "Name or selflink of the network to attach the firewall rule to"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################
variable "description" {
  description = "Description of the firewall rule"
  type        = string
  default     = ""
}

variable "priority" {
  description = "Priority for this rule. This is an integer between 0 and 65535, both inclusive. Lower value of priority implies higher priority."
  type        = number
  default     = 1000
}

variable "direction" {
  description = "Direction of traffic to which this firewall applies, valid values are INGRESS (default) or EGRESS"
  type        = string
  default     = "INGRESS"
}

variable "disabled" {
  description = "Denotes whether the firewall rule is disabled"
  type        = bool
  default     = false
}

variable "source_ranges" {
  description = "If source ranges are specified, the firewall will apply only to traffic that has source IP address in these ranges"
  type        = list(string)
  default     = []
}

variable "source_tags" {
  description = "If source tags are specified, the firewall will apply only to traffic with source IP that belongs to a tag listed in source tags"
  type        = list(string)
  default     = []
}

variable "source_service_accounts" {
  description = "If source service accounts are specified, the firewall will apply only to traffic originating from an instance with a service account in this list"
  type        = list(string)
  default     = []
}

variable "destination_ranges" {
  description = "If destination ranges are specified, the firewall will apply only to traffic that has destination IP address in these ranges"
  type        = list(string)
  default     = []
}

variable "target_tags" {
  description = "A list of instance tags indicating sets of instances located in the network that may make network connections as specified in allowed"
  type        = list(string)
  default     = []
}

variable "target_service_accounts" {
  description = "A list of service accounts indicating sets of instances located in the network that may make network connections as specified in allowed"
  type        = list(string)
  default     = []
}

variable "allow" {
  description = "The list of ALLOW rules specified by this firewall"
  type        = list(any)
  default     = []

  # example of used fields

  # type = list(object({
  #   protocol = string       # required
  #   ports    = list(string) # optional
  # }))
}

variable "deny" {
  description = "The list of DENY rules specified by this firewall"
  type        = list(any)
  default     = []

  # example of used fields

  # type = list(object({
  #   protocol = string       # required
  #   ports    = list(string) # optional
  # }))
}

variable "log_config" {
  description = "value"
  type        = map(any)
  default     = {}

  # example of used fields

  # type = object({
  #   metadata = string # optional
  # })
}
