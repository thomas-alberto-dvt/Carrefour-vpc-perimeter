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
  description = "SSL policy name"
  type        = string
}

variable "region" {
  description = "Google Cloud Region, if value is given, regional SSL policy will be deployed"
  type        = string
  default     = ""
}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
  description = "SSL policy description"
  type        = string
  default     = ""
}

variable "profile" {
  description = "Profile specifies the set of SSL features that can be used by the load balancer when negotiating SSL with clients"
  type        = string # possible values are: COMPATIBLE, MODERN, RESTRICTED
  default     = "COMPATIBLE"
}

variable "min_tls_version" {
  description = "The minimum version of SSL protocol that can be used by the clients to establish a connection with the load balancer"
  type        = string # possible values are: TLS_1_0, TLS_1_1, TLS_1_2
  default     = "TLS_1_2"
}

variable "custom_features" {
  description = "List of features to include in the custom profile, required if profile is 'CUSTOM'"
  type        = list(string)
  default     = []
}
